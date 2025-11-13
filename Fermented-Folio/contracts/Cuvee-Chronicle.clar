;; Premium Vintage Wine Collection Contract
;; Represents fine wines stored in professional cellars with digital provenance

;; Constants
(define-constant cellar-master tx-sender)
(define-constant err-master-only (err u400))
(define-constant err-not-collector (err u401))
(define-constant err-insufficient-bottles (err u402))
(define-constant err-vintage-not-found (err u403))
(define-constant err-invalid-bottle-count (err u404))
(define-constant err-cellar-closed (err u405))
(define-constant err-unauthorized-sommelier (err u406))
(define-constant err-invalid-collector (err u407))
(define-constant err-invalid-entry (err u408))
(define-constant max-bottles u340282366920938463463374607431768211455)

;; Data Variables
(define-data-var collection-name (string-ascii 32) "Vintage Wine Collection")
(define-data-var collection-symbol (string-ascii 10) "VWINE")
(define-data-var bottle-fraction uint u8)
(define-data-var total-bottles uint u0)
(define-data-var cellar-closed bool false)
(define-data-var acquisition-open bool true)
(define-data-var consumption-allowed bool true)

;; Data Maps
(define-map collector-inventory principal uint)
(define-map sharing-agreements {collector: principal, beneficiary: principal} uint)
(define-map certified-sommeliers principal bool)
(define-map vintage-catalog 
  uint 
  {
    vintage-year: uint,
    rating-score: uint,
    vineyard: (string-ascii 100),
    sommelier: principal,
    provenance-seal: (buff 32)
  }
)
(define-map vintage-tracker uint uint)

;; Private Functions
(define-private (is-cellar-master)
  (is-eq tx-sender cellar-master)
)

(define-private (is-certified-sommelier)
  (or (is-cellar-master)
      (default-to false (map-get? certified-sommeliers tx-sender))
  )
)

(define-private (verify-cellar-open)
  (if (var-get cellar-closed)
    err-cellar-closed
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-collection-name)
  (ok (var-get collection-name))
)

(define-read-only (get-collection-symbol) 
  (ok (var-get collection-symbol))
)

(define-read-only (get-bottle-fraction)
  (ok (var-get bottle-fraction))
)

(define-read-only (get-total-bottles)
  (ok (var-get total-bottles))
)

(define-read-only (get-collector-inventory (collector principal))
  (ok (default-to u0 (map-get? collector-inventory collector)))
)

(define-read-only (get-sharing-agreement (collector principal) (beneficiary principal))
  (ok (default-to u0 (map-get? sharing-agreements {collector: collector, beneficiary: beneficiary})))
)

(define-read-only (is-cellar-closed)
  (ok (var-get cellar-closed))
)

(define-read-only (get-vintage-details (vintage-id uint))
  (ok (map-get? vintage-catalog vintage-id))
)

(define-read-only (get-catalog-size)
  (ok (default-to u0 (map-get? vintage-tracker u0)))
)

;; Internal Transfer Function
(define-private (relocate-bottles (sender principal) (receiver principal) (bottle-count uint))
  (let (
    (sender-inventory (default-to u0 (map-get? collector-inventory sender)))
  )
    (if (>= sender-inventory bottle-count)
      (begin
        (map-set collector-inventory sender (- sender-inventory bottle-count))
        (map-set collector-inventory receiver 
          (+ (default-to u0 (map-get? collector-inventory receiver)) bottle-count))
        (ok true)
      )
      err-insufficient-bottles
    )
  )
)

;; Public Functions
(define-public (gift-bottles (bottle-count uint) (receiver principal) (message (optional (buff 34))))
  (begin
    (try! (verify-cellar-open))
    (asserts! (and (> bottle-count u0) (<= bottle-count max-bottles)) err-invalid-bottle-count)
    (asserts! (and (not (is-eq receiver (as-contract tx-sender))) 
                   (not (is-eq receiver 'SP000000000000000000002Q6VF78))) err-invalid-collector)
    (try! (relocate-bottles tx-sender receiver bottle-count))
    (print {action: "gift-bottles", giver: tx-sender, receiver: receiver, bottle-count: bottle-count, message: message})
    (ok true)
  )
)

(define-public (beneficiary-claim (collector principal) (receiver principal) (bottle-count uint))
  (let (
    (agreement (default-to u0 (map-get? sharing-agreements {collector: collector, beneficiary: tx-sender})))
  )
    (try! (verify-cellar-open))
    (asserts! (and (> bottle-count u0) (<= bottle-count max-bottles)) err-invalid-bottle-count)
    (asserts! (and (not (is-eq collector (as-contract tx-sender))) 
                   (not (is-eq collector 'SP000000000000000000002Q6VF78))) err-invalid-collector)
    (asserts! (and (not (is-eq receiver (as-contract tx-sender))) 
                   (not (is-eq receiver 'SP000000000000000000002Q6VF78))) err-invalid-collector)
    (asserts! (>= agreement bottle-count) err-insufficient-bottles)
    (try! (relocate-bottles collector receiver bottle-count))
    (map-set sharing-agreements {collector: collector, beneficiary: tx-sender} (- agreement bottle-count))
    (print {action: "beneficiary-claim", collector: collector, receiver: receiver, bottle-count: bottle-count, beneficiary: tx-sender})
    (ok true)
  )
)

(define-public (establish-sharing (beneficiary principal) (bottle-count uint))
  (begin
    (try! (verify-cellar-open))
    (asserts! (and (> bottle-count u0) (<= bottle-count max-bottles)) err-invalid-bottle-count)
    (asserts! (and (not (is-eq beneficiary (as-contract tx-sender))) 
                   (not (is-eq beneficiary 'SP000000000000000000002Q6VF78))) err-invalid-collector)
    (map-set sharing-agreements {collector: tx-sender, beneficiary: beneficiary} bottle-count)
    (print {action: "establish-sharing", collector: tx-sender, beneficiary: beneficiary, bottle-count: bottle-count})
    (ok true)
  )
)

(define-public (acquire-bottles (receiver principal) (bottle-count uint) (vintage-id uint))
  (begin
    (asserts! (is-certified-sommelier) err-unauthorized-sommelier)
    (asserts! (var-get acquisition-open) err-cellar-closed)
    (asserts! (and (> bottle-count u0) (<= bottle-count max-bottles)) err-invalid-bottle-count)
    (asserts! (and (not (is-eq receiver (as-contract tx-sender))) 
                   (not (is-eq receiver 'SP000000000000000000002Q6VF78))) err-invalid-collector)
    (asserts! (is-some (map-get? vintage-catalog vintage-id)) err-vintage-not-found)
    
    (var-set total-bottles (+ (var-get total-bottles) bottle-count))
    (map-set collector-inventory receiver 
      (+ (default-to u0 (map-get? collector-inventory receiver)) bottle-count))
    (print {action: "acquire-bottles", receiver: receiver, bottle-count: bottle-count, vintage-id: vintage-id})
    (ok true)
  )
)

(define-public (consume-bottles (bottle-count uint))
  (let (
    (inventory (default-to u0 (map-get? collector-inventory tx-sender)))
  )
    (asserts! (var-get consumption-allowed) err-cellar-closed)
    (asserts! (and (> bottle-count u0) (<= bottle-count max-bottles)) err-invalid-bottle-count)
    (asserts! (>= inventory bottle-count) err-insufficient-bottles)
    
    (var-set total-bottles (- (var-get total-bottles) bottle-count))
    (map-set collector-inventory tx-sender (- inventory bottle-count))
    (print {action: "consume-bottles", collector: tx-sender, bottle-count: bottle-count})
    (ok true)
  )
)

(define-public (catalog-vintage 
  (vintage-year uint) 
  (rating-score uint) 
  (vineyard (string-ascii 100))
  (sommelier principal)
  (provenance-seal (buff 32))
)
  (let (
    (vintage-id (+ (default-to u0 (map-get? vintage-tracker u0)) u1))
  )
    (asserts! (is-certified-sommelier) err-unauthorized-sommelier)
    (asserts! (and (> vintage-year u0) (<= vintage-year max-bottles)) err-invalid-bottle-count)
    (asserts! (<= rating-score u1000) err-invalid-bottle-count)
    (asserts! (> (len vineyard) u0) err-invalid-entry)
    (asserts! (and (not (is-eq sommelier (as-contract tx-sender))) 
                   (not (is-eq sommelier 'SP000000000000000000002Q6VF78))) err-invalid-collector)
    (asserts! (is-eq (len provenance-seal) u32) err-invalid-entry)
    
    (map-set vintage-catalog vintage-id {
      vintage-year: vintage-year,
      rating-score: rating-score,
      vineyard: vineyard,
      sommelier: sommelier,
      provenance-seal: provenance-seal
    })
    (map-set vintage-tracker u0 vintage-id)
    (print {action: "catalog-vintage", vintage-id: vintage-id, vintage-year: vintage-year, rating-score: rating-score})
    (ok vintage-id)
  )
)

;; Administrative Functions
(define-public (set-cellar-status (closed bool))
  (begin
    (asserts! (is-cellar-master) err-master-only)
    (var-set cellar-closed closed)
    (print {action: "cellar-status-change", closed: closed})
    (ok true)
  )
)

(define-public (toggle-acquisition (open bool))
  (begin
    (asserts! (is-cellar-master) err-master-only)
    (var-set acquisition-open open)
    (ok true)
  )
)

(define-public (toggle-consumption (allowed bool))
  (begin
    (asserts! (is-cellar-master) err-master-only)
    (var-set consumption-allowed allowed)
    (ok true)
  )
)

(define-public (certify-sommelier (sommelier principal))
  (begin
    (asserts! (is-cellar-master) err-master-only)
    (asserts! (and (not (is-eq sommelier (as-contract tx-sender))) 
                   (not (is-eq sommelier 'SP000000000000000000002Q6VF78))) err-invalid-collector)
    (map-set certified-sommeliers sommelier true)
    (print {action: "sommelier-certified", sommelier: sommelier})
    (ok true)
  )
)

(define-public (revoke-sommelier (sommelier principal))
  (begin
    (asserts! (is-cellar-master) err-master-only)
    (asserts! (and (not (is-eq sommelier (as-contract tx-sender))) 
                   (not (is-eq sommelier 'SP000000000000000000002Q6VF78))) err-invalid-collector)
    (map-delete certified-sommeliers sommelier)
    (print {action: "sommelier-revoked", sommelier: sommelier})
    (ok true)
  )
)

;; Emergency Functions
(define-public (emergency-bottle-recovery (source principal) (destination principal) (bottle-count uint))
  (begin
    (asserts! (is-cellar-master) err-master-only)
    (asserts! (var-get cellar-closed) err-cellar-closed)
    (asserts! (and (> bottle-count u0) (<= bottle-count max-bottles)) err-invalid-bottle-count)
    (asserts! (and (not (is-eq source (as-contract tx-sender))) 
                   (not (is-eq source 'SP000000000000000000002Q6VF78))) err-invalid-collector)
    (asserts! (and (not (is-eq destination (as-contract tx-sender))) 
                   (not (is-eq destination 'SP000000000000000000002Q6VF78))) err-invalid-collector)
    (try! (relocate-bottles source destination bottle-count))
    (print {action: "emergency-bottle-recovery", source: source, destination: destination, bottle-count: bottle-count})
    (ok true)
  )
)