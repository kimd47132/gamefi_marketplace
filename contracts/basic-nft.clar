;; title: basic-nft
;; version: 1.0.0
;; summary: Basic NFT contract for GameFi marketplace
;; description: A simple NFT contract that supports minting, transferring, and metadata management

;; traits
;; (impl-trait 'SP2PABAF9FTAJYNFZH93XENAJ8FVY99RRM50D2JG9.nft-trait.nft-trait)

;; token definitions
(define-non-fungible-token basic-nft uint)

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_OWNER_ONLY (err u100))
(define-constant ERR_NOT_TOKEN_OWNER (err u101))
(define-constant ERR_TOKEN_NOT_FOUND (err u102))
(define-constant ERR_METADATA_FROZEN (err u103))
(define-constant ERR_INVALID_TOKEN_ID (err u104))

;; data vars
(define-data-var last-token-id uint u0)
(define-data-var base-token-uri (string-ascii 256) "https://api.gamefi-marketplace.com/metadata/")

;; data maps
(define-map token-metadata
  uint
  {
    name: (string-ascii 64),
    description: (string-ascii 256),
    image-uri: (string-ascii 256),
    metadata: (string-ascii 512),
    created-at: uint,
    creator: principal,
  }
)

(define-map token-frozen
  uint
  bool
)

;; public functions

;; Mint a new NFT
(define-public (mint
    (recipient principal)
    (name (string-ascii 64))
    (description (string-ascii 256))
    (image-uri (string-ascii 256))
    (metadata (string-ascii 512))
  )
  (let ((token-id (+ (var-get last-token-id) u1)))
    (try! (nft-mint? basic-nft token-id recipient))
    (map-set token-metadata token-id {
      name: name,
      description: description,
      image-uri: image-uri,
      metadata: metadata,
      created-at: stacks-block-height,
      creator: tx-sender,
    })
    (var-set last-token-id token-id)
    (ok token-id)
  )
)

;; Transfer NFT
(define-public (transfer
    (token-id uint)
    (sender principal)
    (recipient principal)
  )
  (begin
    (asserts! (is-eq tx-sender sender) ERR_NOT_TOKEN_OWNER)
    (try! (nft-transfer? basic-nft token-id sender recipient))
    (ok true)
  )
)

;; Burn NFT
(define-public (burn (token-id uint))
  (let ((owner (unwrap! (nft-get-owner? basic-nft token-id) ERR_TOKEN_NOT_FOUND)))
    (asserts! (is-eq tx-sender owner) ERR_NOT_TOKEN_OWNER)
    (try! (nft-burn? basic-nft token-id owner))
    (map-delete token-metadata token-id)
    (map-delete token-frozen token-id)
    (ok true)
  )
)

;; Update metadata (only if not frozen)
(define-public (update-metadata
    (token-id uint)
    (name (string-ascii 64))
    (description (string-ascii 256))
    (image-uri (string-ascii 256))
    (metadata (string-ascii 512))
  )
  (let ((owner (unwrap! (nft-get-owner? basic-nft token-id) ERR_TOKEN_NOT_FOUND)))
    (asserts! (is-eq tx-sender owner) ERR_NOT_TOKEN_OWNER)
    (asserts! (not (default-to false (map-get? token-frozen token-id)))
      ERR_METADATA_FROZEN
    )
    (map-set token-metadata token-id {
      name: name,
      description: description,
      image-uri: image-uri,
      metadata: metadata,
      created-at: (get created-at (unwrap-panic (map-get? token-metadata token-id))),
      creator: (get creator (unwrap-panic (map-get? token-metadata token-id))),
    })
    (ok true)
  )
)

;; Freeze metadata (irreversible)
(define-public (freeze-metadata (token-id uint))
  (let ((owner (unwrap! (nft-get-owner? basic-nft token-id) ERR_TOKEN_NOT_FOUND)))
    (asserts! (is-eq tx-sender owner) ERR_NOT_TOKEN_OWNER)
    (map-set token-frozen token-id true)
    (ok true)
  )
)

;; Set base URI (contract owner only)
(define-public (set-base-token-uri (new-base-uri (string-ascii 256)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (var-set base-token-uri new-base-uri)
    (ok true)
  )
)

;; read only functions

;; Get last token ID
(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

;; Get token URI
(define-read-only (get-token-uri (token-id uint))
  (ok (some (var-get base-token-uri)))
)

;; Get token metadata
(define-read-only (get-token-metadata (token-id uint))
  (ok (map-get? token-metadata token-id))
)

;; Get token owner
(define-read-only (get-owner (token-id uint))
  (ok (nft-get-owner? basic-nft token-id))
)

;; Check if metadata is frozen
(define-read-only (is-metadata-frozen (token-id uint))
  (ok (default-to false (map-get? token-frozen token-id)))
)

;; Get base token URI
(define-read-only (get-base-token-uri)
  (ok (var-get base-token-uri))
)

;; Get contract info
(define-read-only (get-contract-info)
  (ok {
    name: "Basic NFT",
    version: "1.0.0",
    total-supply: (var-get last-token-id),
    contract-owner: CONTRACT_OWNER,
  })
)

;; private functions
