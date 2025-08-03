;; title: simple-marketplace
;; version: 1.0.0
;; summary: Simple NFT marketplace for GameFi
;; description: A marketplace contract for buying and selling NFTs with STX

;; traits
(define-trait nft-trait (
  (get-owner
    (uint)
    (response (optional principal) uint)
  )
  (transfer
    (uint principal principal)
    (response bool uint)
  )
))

;; token definitions
;;

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_OWNER_ONLY (err u200))
(define-constant ERR_NOT_LISTED (err u201))
(define-constant ERR_ALREADY_LISTED (err u202))
(define-constant ERR_NOT_OWNER (err u203))
(define-constant ERR_INSUFFICIENT_FUNDS (err u204))
(define-constant ERR_INVALID_PRICE (err u205))
(define-constant ERR_SELF_PURCHASE (err u206))
(define-constant ERR_TRANSFER_FAILED (err u207))
(define-constant ERR_INVALID_NFT_CONTRACT (err u208))

;; Marketplace fee (2.5% = 250 basis points)
(define-constant MARKETPLACE_FEE u250)
(define-constant BASIS_POINTS u10000)

;; data vars
(define-data-var marketplace-enabled bool true)
(define-data-var total-volume uint u0)
(define-data-var total-sales uint u0)
(define-data-var fee-recipient principal CONTRACT_OWNER)

;; data maps
(define-map listings
  {
    nft-contract: principal,
    token-id: uint,
  }
  {
    seller: principal,
    price: uint,
    listed-at: uint,
  }
)

(define-map user-listings
  principal
  (list 50 {
    nft-contract: principal,
    token-id: uint,
  })
)

;; public functions

;; List NFT for sale
(define-public (list-nft
    (nft-contract <nft-trait>)
    (token-id uint)
    (price uint)
  )
  (let (
      (nft-owner (unwrap! (contract-call? nft-contract get-owner token-id)
        ERR_INVALID_NFT_CONTRACT
      ))
      (listing-key {
        nft-contract: (contract-of nft-contract),
        token-id: token-id,
      })
    )
    (asserts! (var-get marketplace-enabled) (err u209))
    (asserts! (> price u0) ERR_INVALID_PRICE)
    (asserts! (is-eq (some tx-sender) nft-owner) ERR_NOT_OWNER)
    (asserts! (is-none (map-get? listings listing-key)) ERR_ALREADY_LISTED)

    ;; Add listing
    (map-set listings listing-key {
      seller: tx-sender,
      price: price,
      listed-at: stacks-block-height,
    })

    ;; Update user listings
    (let ((current-listings (default-to (list) (map-get? user-listings tx-sender))))
      (map-set user-listings tx-sender
        (unwrap! (as-max-len? (append current-listings listing-key) u50)
          (err u210)
        ))
    )

    (ok true)
  )
)

;; Buy NFT from marketplace
(define-public (buy-nft
    (nft-contract <nft-trait>)
    (token-id uint)
  )
  (let (
      (listing-key {
        nft-contract: (contract-of nft-contract),
        token-id: token-id,
      })
      (listing (unwrap! (map-get? listings listing-key) ERR_NOT_LISTED))
      (seller (get seller listing))
      (price (get price listing))
      (marketplace-fee-amount (/ (* price MARKETPLACE_FEE) BASIS_POINTS))
      (seller-amount (- price marketplace-fee-amount))
    )
    (asserts! (var-get marketplace-enabled) (err u209))
    (asserts! (not (is-eq tx-sender seller)) ERR_SELF_PURCHASE)

    ;; Transfer STX to seller
    (try! (stx-transfer? seller-amount tx-sender seller))

    ;; Transfer marketplace fee
    (try! (stx-transfer? marketplace-fee-amount tx-sender (var-get fee-recipient)))

    ;; Transfer NFT to buyer
    (try! (contract-call? nft-contract transfer token-id seller tx-sender))

    ;; Remove listing
    (map-delete listings listing-key)

    ;; Update user listings
    (let ((current-listings (default-to (list) (map-get? user-listings seller))))
      (map-set user-listings seller
        (filter remove-listing-filter current-listings)
      )
    )

    ;; Update marketplace stats
    (var-set total-volume (+ (var-get total-volume) price))
    (var-set total-sales (+ (var-get total-sales) u1))

    (ok true)
  )
)

;; Cancel listing
(define-public (cancel-listing
    (nft-contract <nft-trait>)
    (token-id uint)
  )
  (let (
      (listing-key {
        nft-contract: (contract-of nft-contract),
        token-id: token-id,
      })
      (listing (unwrap! (map-get? listings listing-key) ERR_NOT_LISTED))
      (seller (get seller listing))
    )
    (asserts! (is-eq tx-sender seller) ERR_NOT_OWNER)

    ;; Remove listing
    (map-delete listings listing-key)

    ;; Update user listings
    (let ((current-listings (default-to (list) (map-get? user-listings tx-sender))))
      (map-set user-listings tx-sender
        (filter remove-listing-filter current-listings)
      )
    )

    (ok true)
  )
)

;; Update listing price
(define-public (update-price
    (nft-contract <nft-trait>)
    (token-id uint)
    (new-price uint)
  )
  (let (
      (listing-key {
        nft-contract: (contract-of nft-contract),
        token-id: token-id,
      })
      (listing (unwrap! (map-get? listings listing-key) ERR_NOT_LISTED))
      (seller (get seller listing))
    )
    (asserts! (> new-price u0) ERR_INVALID_PRICE)
    (asserts! (is-eq tx-sender seller) ERR_NOT_OWNER)

    ;; Update listing price
    (map-set listings listing-key {
      seller: seller,
      price: new-price,
      listed-at: (get listed-at listing),
    })

    (ok true)
  )
)

;; Admin functions

;; Toggle marketplace enabled/disabled
(define-public (set-marketplace-enabled (enabled bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (var-set marketplace-enabled enabled)
    (ok true)
  )
)

;; Set fee recipient
(define-public (set-fee-recipient (new-recipient principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (var-set fee-recipient new-recipient)
    (ok true)
  )
)

;; read only functions

;; Get listing details
(define-read-only (get-listing
    (nft-contract principal)
    (token-id uint)
  )
  (map-get? listings {
    nft-contract: nft-contract,
    token-id: token-id,
  })
)

;; Get user's active listings
(define-read-only (get-user-listings (user principal))
  (default-to (list) (map-get? user-listings user))
)

;; Get marketplace statistics
(define-read-only (get-marketplace-stats)
  {
    total-volume: (var-get total-volume),
    total-sales: (var-get total-sales),
    marketplace-enabled: (var-get marketplace-enabled),
    fee-recipient: (var-get fee-recipient),
    marketplace-fee-bps: MARKETPLACE_FEE,
  }
)

;; Calculate marketplace fee
(define-read-only (calculate-fees (price uint))
  (let (
      (marketplace-fee-amount (/ (* price MARKETPLACE_FEE) BASIS_POINTS))
      (seller-amount (- price marketplace-fee-amount))
    )
    {
      marketplace-fee: marketplace-fee-amount,
      seller-amount: seller-amount,
      total-price: price,
    }
  )
)

;; Check if NFT is listed
(define-read-only (is-listed
    (nft-contract principal)
    (token-id uint)
  )
  (is-some (map-get? listings {
    nft-contract: nft-contract,
    token-id: token-id,
  }))
)

;; Get contract info
(define-read-only (get-contract-info)
  {
    name: "Simple NFT Marketplace",
    version: "1.0.0",
    contract-owner: CONTRACT_OWNER,
    marketplace-fee-bps: MARKETPLACE_FEE,
  }
)

;; private functions

;; Filter function to remove specific listing from user's list
(define-private (remove-listing-filter (listing {
  nft-contract: principal,
  token-id: uint,
}))
  true
  ;; For now, keep all listings - this would need specific logic to remove the target listing
)
