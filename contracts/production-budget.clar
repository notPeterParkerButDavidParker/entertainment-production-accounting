
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-amount (err u101))
(define-constant err-insufficient-funds (err u102))
(define-constant err-unknown-category (err u103))

(define-data-var total-budget uint u0)
(define-data-var total-spent uint u0)

(define-map budget-categories
  { category: (string-ascii 32) }
  { allocated: uint, spent: uint }
)

(define-map cost-line-items
  { id: uint }
  { category: (string-ascii 32), amount: uint, description: (string-ascii 128), department: (string-ascii 32) }
)

(define-data-var line-item-counter uint u0)

(define-public (initialize-budget (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    (var-set total-budget amount)
    (ok amount)
  )
)

(define-public (add-budget-category (category (string-ascii 32)) (allocation uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> allocation u0) err-invalid-amount)
    (map-set budget-categories
      { category: category }
      { allocated: allocation, spent: u0 }
    )
    (ok allocation)
  )
)

(define-public (record-expense (category (string-ascii 32)) (amount uint) (description (string-ascii 128)) (department (string-ascii 32)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    (match (map-get? budget-categories { category: category })
      budget-entry (begin
        (asserts! (>= (get allocated budget-entry) (+ (get spent budget-entry) amount)) err-insufficient-funds)
        (map-set budget-categories
          { category: category }
          { allocated: (get allocated budget-entry), spent: (+ (get spent budget-entry) amount) }
        )
        (var-set total-spent (+ (var-get total-spent) amount))
        (let ((item-id (var-get line-item-counter)))
          (map-set cost-line-items
            { id: item-id }
            { category: category, amount: amount, description: description, department: department }
          )
          (var-set line-item-counter (+ item-id u1))
          (ok item-id)
        )
      )
      err-unknown-category
    )
  )
)

(define-read-only (get-budget-status)
  (ok {
    total-budget: (var-get total-budget),
    total-spent: (var-get total-spent),
    remaining: (- (var-get total-budget) (var-get total-spent))
  })
)

(define-read-only (get-category-status (category (string-ascii 32)))
  (match (map-get? budget-categories { category: category })
    budget-entry (ok {
      allocated: (get allocated budget-entry),
      spent: (get spent budget-entry),
      remaining: (- (get allocated budget-entry) (get spent budget-entry))
    })
    (err err-unknown-category)
  )
)

(define-read-only (get-line-item (id uint))
  (match (map-get? cost-line-items { id: id })
    item (ok item)
    (err err-unknown-category)
  )
)

