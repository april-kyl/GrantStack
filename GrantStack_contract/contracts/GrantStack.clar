;; title: GrantStack
;; version: 1.0.0
;; summary: A smart contract for managing bounties for grant allocation frameworks
;; description: Non-profit communities fund bounties that organizations can claim by implementing grant allocation frameworks

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-insufficient-funds (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-bounty-claimed (err u105))
(define-constant err-bounty-not-active (err u106))
(define-constant err-invalid-amount (err u107))

;; data vars
(define-data-var bounty-nonce uint u0)

;; data maps
;; Stores bounty information
(define-map bounties
    uint
    {
        creator: principal,
        title: (string-ascii 100),
        description: (string-utf8 500),
        amount: uint,
        claimed: bool,
        claimer: (optional principal),
        framework-url: (optional (string-utf8 200)),
        created-at: uint,
        claimed-at: (optional uint)
    }
)

;; Stores organization submissions for bounties
(define-map submissions
    { bounty-id: uint, organization: principal }
    {
        framework-url: (string-utf8 200),
        description: (string-utf8 500),
        submitted-at: uint,
        approved: bool
    }
)

;; Tracks community members (for access control if needed)
(define-map community-members
    principal
    {
        joined-at: uint,
        active: bool
    }
)

;; public functions

;; Create a new bounty for a grant allocation framework
(define-public (create-bounty (title (string-ascii 100)) (description (string-utf8 500)) (amount uint))
    (let
        (
            (bounty-id (+ (var-get bounty-nonce) u1))
            (block-height-val stacks-block-height)
        )
        (asserts! (> amount u0) err-invalid-amount)
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (map-set bounties bounty-id
            {
                creator: tx-sender,
                title: title,
                description: description,
                amount: amount,
                claimed: false,
                claimer: none,
                framework-url: none,
                created-at: block-height-val,
                claimed-at: none
            }
        )
        (var-set bounty-nonce bounty-id)
        (ok bounty-id)
    )
)

;; Submit a framework implementation for a bounty
(define-public (submit-framework (bounty-id uint) (framework-url (string-utf8 200)) (description (string-utf8 500)))
    (let
        (
            (bounty (unwrap! (map-get? bounties bounty-id) err-not-found))
            (block-height-val stacks-block-height)
        )
        (asserts! (not (get claimed bounty)) err-bounty-claimed)
        (map-set submissions
            { bounty-id: bounty-id, organization: tx-sender }
            {
                framework-url: framework-url,
                description: description,
                submitted-at: block-height-val,
                approved: false
            }
        )
        (ok true)
    )
)

;; Approve a submission and award the bounty (only bounty creator can approve)
(define-public (approve-submission (bounty-id uint) (organization principal))
    (let
        (
            (bounty (unwrap! (map-get? bounties bounty-id) err-not-found))
            (submission (unwrap! (map-get? submissions { bounty-id: bounty-id, organization: organization }) err-not-found))
            (block-height-val stacks-block-height)
        )
        (asserts! (is-eq tx-sender (get creator bounty)) err-unauthorized)
        (asserts! (not (get claimed bounty)) err-bounty-claimed)

        ;; Update submission as approved
        (map-set submissions
            { bounty-id: bounty-id, organization: organization }
            (merge submission { approved: true })
        )

        ;; Update bounty as claimed
        (map-set bounties bounty-id
            (merge bounty {
                claimed: true,
                claimer: (some organization),
                framework-url: (some (get framework-url submission)),
                claimed-at: (some block-height-val)
            })
        )

        ;; Transfer bounty amount to the organization
        (try! (as-contract (stx-transfer? (get amount bounty) tx-sender organization)))
        (ok true)
    )
)

;; Cancel a bounty and refund the creator (only if not claimed)
(define-public (cancel-bounty (bounty-id uint))
    (let
        (
            (bounty (unwrap! (map-get? bounties bounty-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get creator bounty)) err-unauthorized)
        (asserts! (not (get claimed bounty)) err-bounty-claimed)

        ;; Mark bounty as claimed to prevent further submissions
        (map-set bounties bounty-id
            (merge bounty { claimed: true })
        )

        ;; Refund the creator
        (try! (as-contract (stx-transfer? (get amount bounty) tx-sender (get creator bounty))))
        (ok true)
    )
)

;; Join the community (organizations can register)
(define-public (join-community)
    (let
        (
            (block-height-val stacks-block-height)
        )
        (map-set community-members tx-sender
            {
                joined-at: block-height-val,
                active: true
            }
        )
        (ok true)
    )
)

;; read only functions

;; Get bounty details by ID
(define-read-only (get-bounty (bounty-id uint))
    (map-get? bounties bounty-id)
)

;; Get submission details
(define-read-only (get-submission (bounty-id uint) (organization principal))
    (map-get? submissions { bounty-id: bounty-id, organization: organization })
)

;; Get current bounty nonce (total number of bounties created)
(define-read-only (get-bounty-count)
    (ok (var-get bounty-nonce))
)

;; Check if an address is a community member
(define-read-only (is-community-member (address principal))
    (match (map-get? community-members address)
        member (get active member)
        false
    )
)

;; Get community member details
(define-read-only (get-community-member (address principal))
    (map-get? community-members address)
)
