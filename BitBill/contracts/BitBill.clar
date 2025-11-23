;; BitBill - Bitcoin Invoice System on Stacks
;; A decentralized invoice management system for Bitcoin payments

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-paid (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-invoice-expired (err u105))

;; Data Variables
(define-data-var invoice-nonce uint u0)

;; Invoice Status
(define-constant status-pending u0)
(define-constant status-paid u1)
(define-constant status-cancelled u2)

;; Data Maps
(define-map invoices
  { invoice-id: uint }
  {
    merchant: principal,
    customer: (optional principal),
    amount: uint,
    description: (string-ascii 256),
    status: uint,
    created-at: uint,
    due-date: uint,
    paid-at: (optional uint),
    paid-by: (optional principal)
  }
)

(define-map merchant-invoices
  { merchant: principal, invoice-id: uint }
  { active: bool }
)

(define-map customer-invoices
  { customer: principal, invoice-id: uint }
  { active: bool }
)

;; Read-only functions

(define-read-only (get-invoice (invoice-id uint))
  (map-get? invoices { invoice-id: invoice-id })
)

(define-read-only (get-invoice-nonce)
  (var-get invoice-nonce)
)

(define-read-only (is-invoice-paid (invoice-id uint))
  (match (map-get? invoices { invoice-id: invoice-id })
    invoice (is-eq (get status invoice) status-paid)
    false
  )
)

(define-read-only (is-invoice-expired (invoice-id uint))
  (match (map-get? invoices { invoice-id: invoice-id })
    invoice (> stacks-block-height (get due-date invoice))
    false
  )
)

;; Public functions

(define-public (create-invoice 
  (amount uint)
  (description (string-ascii 256))
  (due-date uint)
  (customer (optional principal))
)
  (let
    (
      (invoice-id (+ (var-get invoice-nonce) u1))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (> due-date stacks-block-height) err-invalid-amount)
    
    (map-set invoices
      { invoice-id: invoice-id }
      {
        merchant: tx-sender,
        customer: customer,
        amount: amount,
        description: description,
        status: status-pending,
        created-at: stacks-block-height,
        due-date: due-date,
        paid-at: none,
        paid-by: none
      }
    )
    
    (map-set merchant-invoices
      { merchant: tx-sender, invoice-id: invoice-id }
      { active: true }
    )
    
    ;; If customer is specified, add to their invoice list
    (match customer
      cust (map-set customer-invoices
        { customer: cust, invoice-id: invoice-id }
        { active: true }
      )
      true
    )
    
    (var-set invoice-nonce invoice-id)
    (ok invoice-id)
  )
)

(define-public (pay-invoice (invoice-id uint))
  (let
    (
      (invoice (unwrap! (map-get? invoices { invoice-id: invoice-id }) err-not-found))
      (amount (get amount invoice))
    )
    ;; Check invoice is not already paid
    (asserts! (is-eq (get status invoice) status-pending) err-already-paid)
    
    ;; Check invoice is not expired
    (asserts! (<= stacks-block-height (get due-date invoice)) err-invoice-expired)
    
    ;; If customer is specified, ensure only they can pay
    (match (get customer invoice)
      specified-customer (asserts! (is-eq tx-sender specified-customer) err-unauthorized)
      true
    )
    
    ;; Transfer STX from payer to merchant
    (try! (stx-transfer? amount tx-sender (get merchant invoice)))
    
    ;; Update invoice status
    (map-set invoices
      { invoice-id: invoice-id }
      (merge invoice {
        status: status-paid,
        paid-at: (some stacks-block-height),
        paid-by: (some tx-sender)
      })
    )
    
    ;; Add to customer's paid invoices if not already tracked
    (map-set customer-invoices
      { customer: tx-sender, invoice-id: invoice-id }
      { active: true }
    )
    
    (ok true)
  )
)

(define-public (cancel-invoice (invoice-id uint))
  (let
    (
      (invoice (unwrap! (map-get? invoices { invoice-id: invoice-id }) err-not-found))
    )
    ;; Only merchant can cancel
    (asserts! (is-eq tx-sender (get merchant invoice)) err-unauthorized)
    
    ;; Can only cancel pending invoices
    (asserts! (is-eq (get status invoice) status-pending) err-already-paid)
    
    ;; Update invoice status
    (map-set invoices
      { invoice-id: invoice-id }
      (merge invoice { status: status-cancelled })
    )
    
    (ok true)
  )
)

(define-public (update-invoice-due-date (invoice-id uint) (new-due-date uint))
  (let
    (
      (invoice (unwrap! (map-get? invoices { invoice-id: invoice-id }) err-not-found))
    )
    ;; Only merchant can update
    (asserts! (is-eq tx-sender (get merchant invoice)) err-unauthorized)
    
    ;; Can only update pending invoices
    (asserts! (is-eq (get status invoice) status-pending) err-already-paid)
    
    ;; New due date must be in the future
    (asserts! (> new-due-date stacks-block-height) err-invalid-amount)
    
    ;; Update due date
    (map-set invoices
      { invoice-id: invoice-id }
      (merge invoice { due-date: new-due-date })
    )
    
    (ok true)
  )
)