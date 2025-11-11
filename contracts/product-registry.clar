;; product-registry
;; Fashion marketplace with authenticity verification and designer credentials

;; Constants
(define-constant err-unauthorized (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-not-verified (err u103))
(define-constant err-invalid-price (err u104))
(define-constant err-not-owner (err u105))
(define-constant err-already-verified (err u106))

(define-data-var product-id-nonce uint u0)
(define-data-var transfer-id-nonce uint u0)

;; Designer profiles
(define-map designers
  { designer: principal }
  {
    name: (string-ascii 100),
    brand: (string-ascii 100),
    is-verified: bool,
    total-products: uint,
    joined-at: uint
  }
)

;; Fashion products
(define-map products
  { product-id: uint }
  {
    designer: principal,
    owner: principal,
    name: (string-ascii 100),
    description: (string-ascii 500),
    category: (string-ascii 50),
    size: (string-ascii 20),
    color: (string-ascii 30),
    price: uint,
    certificate-hash: (buff 32),
    is-authentic: bool,
    total-transfers: uint,
    created-at: uint
  }
)

;; Provenance tracking
(define-map transfers
  { transfer-id: uint }
  {
    product-id: uint,
    from: principal,
    to: principal,
    price: uint,
    transferred-at: uint
  }
)

;; Product ownership history
(define-map ownership-history
  { product-id: uint, seq: uint }
  { owner: principal, timestamp: uint }
)

;; Private helpers
(define-private (is-designer-verified (designer principal))
  (match (map-get? designers { designer: designer })
    profile (get is-verified profile)
    false
  )
)

;; Public: register as designer
(define-public (register-designer
  (name (string-ascii 100))
  (brand (string-ascii 100)))
  (let ((designer tx-sender))
    (asserts! (is-none (map-get? designers { designer: designer })) err-already-exists)
    (map-set designers { designer: designer }
      {
        name: name,
        brand: brand,
        is-verified: false,
        total-products: u0,
        joined-at: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Public: verify designer (self-verification for simplicity)
(define-public (verify-designer (designer principal))
  (let ((profile (unwrap! (map-get? designers { designer: designer }) err-not-found)))
    (asserts! (not (get is-verified profile)) err-already-verified)
    (map-set designers { designer: designer }
      (merge profile { is-verified: true })
    )
    (ok true)
  )
)

;; Public: register product
(define-public (register-product
  (name (string-ascii 100))
  (description (string-ascii 500))
  (category (string-ascii 50))
  (size (string-ascii 20))
  (color (string-ascii 30))
  (price uint)
  (certificate-hash (buff 32)))
  (let (
    (designer tx-sender)
    (product-id (+ (var-get product-id-nonce) u1))
  )
    (asserts! (is-designer-verified designer) err-not-verified)
    (asserts! (> price u0) err-invalid-price)
    (let ((profile (unwrap! (map-get? designers { designer: designer }) err-not-found)))
      (map-set designers { designer: designer }
        (merge profile { total-products: (+ (get total-products profile) u1) })
      )
    )
    (map-set products { product-id: product-id }
      {
        designer: designer,
        owner: designer,
        name: name,
        description: description,
        category: category,
        size: size,
        color: color,
        price: price,
        certificate-hash: certificate-hash,
        is-authentic: true,
        total-transfers: u0,
        created-at: stacks-block-height
      }
    )
    (map-set ownership-history { product-id: product-id, seq: u0 }
      { owner: designer, timestamp: stacks-block-height }
    )
    (var-set product-id-nonce product-id)
    (ok product-id)
  )
)

;; Public: transfer product
(define-public (transfer-product (product-id uint) (new-owner principal) (sale-price uint))
  (let (
    (product (unwrap! (map-get? products { product-id: product-id }) err-not-found))
    (transfer-id (+ (var-get transfer-id-nonce) u1))
  )
    (asserts! (is-eq (get owner product) tx-sender) err-not-owner)
    (asserts! (> sale-price u0) err-invalid-price)
    (let ((new-seq (+ (get total-transfers product) u1)))
      (map-set transfers { transfer-id: transfer-id }
        {
          product-id: product-id,
          from: tx-sender,
          to: new-owner,
          price: sale-price,
          transferred-at: stacks-block-height
        }
      )
      (map-set ownership-history { product-id: product-id, seq: new-seq }
        { owner: new-owner, timestamp: stacks-block-height }
      )
      (map-set products { product-id: product-id }
        (merge product {
          owner: new-owner,
          price: sale-price,
          total-transfers: new-seq
        })
      )
      (var-set transfer-id-nonce transfer-id)
      (ok transfer-id)
    )
  )
)

;; Public: update product price
(define-public (update-price (product-id uint) (new-price uint))
  (let ((product (unwrap! (map-get? products { product-id: product-id }) err-not-found)))
    (asserts! (is-eq (get owner product) tx-sender) err-not-owner)
    (asserts! (> new-price u0) err-invalid-price)
    (map-set products { product-id: product-id }
      (merge product { price: new-price })
    )
    (ok true)
  )
)

;; Read-only: get designer
(define-read-only (get-designer (designer principal))
  (ok (map-get? designers { designer: designer }))
)

;; Read-only: get product
(define-read-only (get-product (product-id uint))
  (ok (map-get? products { product-id: product-id }))
)

;; Read-only: get transfer
(define-read-only (get-transfer (transfer-id uint))
  (ok (map-get? transfers { transfer-id: transfer-id }))
)

;; Read-only: get ownership record
(define-read-only (get-ownership-record (product-id uint) (seq uint))
  (ok (map-get? ownership-history { product-id: product-id, seq: seq }))
)

;; Read-only: verify authenticity
(define-read-only (verify-authenticity (product-id uint) (certificate-hash (buff 32)))
  (match (map-get? products { product-id: product-id })
    product (ok (and 
      (get is-authentic product)
      (is-eq (get certificate-hash product) certificate-hash)
    ))
    (ok false)
  )
)

;; Read-only: check designer verification
(define-read-only (is-verified-designer (designer principal))
  (ok (is-designer-verified designer))
)

;; Read-only: get product count
(define-read-only (get-product-count)
  (ok (var-get product-id-nonce))
)

