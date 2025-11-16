
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-INVALID-AMOUNT (err u102))

(define-data-var contract-owner principal tx-sender)

(define-map student-profiles
  { student: principal }
  {
    total-aid-received: uint,
    debt-amount: uint,
    last-updated: uint
  }
)

(define-map scholarship-records
  { student: principal, scholarship-id: uint }
  {
    amount: uint,
    name: (string-ascii 100),
    date-awarded: uint
  }
)

(define-data-var next-scholarship-id uint u0)

(define-public (register-student (debt uint))
  (begin
    (map-insert student-profiles
      { student: tx-sender }
      {
        total-aid-received: u0,
        debt-amount: debt,
        last-updated: u1
      }
    )
    (ok true)
  )
)

(define-public (record-scholarship (scholarship-name (string-ascii 100)) (amount uint))
  (let ((scholarship-id (var-get next-scholarship-id)))
    (begin
      (map-insert scholarship-records
        { student: tx-sender, scholarship-id: scholarship-id }
        {
          amount: amount,
          name: scholarship-name,
          date-awarded: u1
        }
      )
      (var-set next-scholarship-id (+ scholarship-id u1))
      (ok scholarship-id)
    )
  )
)

(define-public (update-debt (new-debt uint))
  (let ((profile (map-get? student-profiles { student: tx-sender })))
    (match profile
      profile-data
        (ok (map-set student-profiles
          { student: tx-sender }
          (merge profile-data { debt-amount: new-debt, last-updated: u1 })
        ))
      (err ERR-NOT-FOUND)
    )
  )
)

(define-read-only (get-student-profile (student principal))
  (map-get? student-profiles { student: student })
)

(define-read-only (get-scholarship (student principal) (scholarship-id uint))
  (map-get? scholarship-records { student: student, scholarship-id: scholarship-id })
)

(define-read-only (get-current-scholarship-id)
  (var-get next-scholarship-id)
)

