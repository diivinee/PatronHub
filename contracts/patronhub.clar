;; PatronHub - Decentralized Creator Support Network

(define-trait supporter-pass-trait
  (
    (transfer (uint principal principal) (response bool uint))
    (get-owner (uint) (response (optional principal) uint))
    (get-last-token-id () (response uint uint))
    (get-token-uri (uint) (response (optional (string-utf8 256)) uint))
  )
)

(define-constant ERR-ACCESS-DENIED (err u400))
(define-constant ERR-PLEDGE-TOO-SMALL (err u401))
(define-constant ERR-OPERATION-BLOCKED (err u402))
(define-constant ERR-REWARD-COLLECTED (err u403))
(define-constant ERR-BAD-ADDRESS (err u404))
(define-constant ERR-HALTED (err u405))
(define-constant ERR-FAILED-TX (err u406))
(define-constant ERR-BALANCE-LOW (err u407))
(define-constant ERR-PASS-INVALID (err u408))
(define-constant ERR-SUPPORTER-MISSING (err u409))
(define-constant ERR-NO-AMOUNT (err u410))

(define-constant hub-owner tx-sender)
(define-constant pass-uri "https://patronhub.art/supporter-pass")
(define-constant vip-multiplier u25)
(define-constant loyalty-boost u15)
(define-constant month-in-blocks u4320)

(define-data-var min-pledge-amount uint u1500000)
(define-data-var total-pledges uint u0)
(define-data-var supporter-base uint u0)
(define-data-var hub-halted bool false)
(define-data-var pledge-id-tracker uint u0)

(define-map supporter-profile 
    principal 
    {
        lifetime-pledges: uint,
        support-count: uint,
        last-pledge-block: uint,
        vip-collected: bool,
        monthly-consistency: uint
    }
)

(define-map pledge-history 
    uint 
    {
        supporter: principal,
        pledge-value: uint,
        block-timestamp: uint,
        pass-id: uint,
        creator-category: (optional (string-ascii 64))
    }
)

(define-fungible-token loyalty-tokens)

(define-private (verify-owner)
    (is-eq tx-sender hub-owner)
)

(define-private (get-supporter-data (patron principal))
    (default-to 
        {
            lifetime-pledges: u0,
            support-count: u0,
            last-pledge-block: u0,
            vip-collected: false,
            monthly-consistency: u0
        }
        (map-get? supporter-profile patron)
    )
)

(define-private (update-supporter-metrics (patron principal) (pledge uint))
    (let (
        (data (get-supporter-data patron))
        (new-support-count (+ (get support-count data) u1))
        (new-lifetime (+ (get lifetime-pledges data) pledge))
        (consistency (get monthly-consistency data))
        (last-block (get last-pledge-block data))
        (new-consistency (if (< (- block-height last-block) month-in-blocks)
            (+ consistency u1)
            u1))
    )
    (map-set supporter-profile 
        patron
        {
            lifetime-pledges: new-lifetime,
            support-count: new-support-count,
            last-pledge-block: block-height,
            vip-collected: (get vip-collected data),
            monthly-consistency: new-consistency
        }
    ))
)

(define-public (pledge-to-creator (amount uint) (category (optional (string-ascii 64))))
    (begin
        (asserts! (not (var-get hub-halted)) ERR-HALTED)
        (asserts! (> amount u0) ERR-NO-AMOUNT)
        (asserts! (>= amount (var-get min-pledge-amount)) ERR-PLEDGE-TOO-SMALL)
        
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        
        (var-set total-pledges (+ (var-get total-pledges) amount))
        (update-supporter-metrics tx-sender amount)
        
        (try! (ft-mint? loyalty-tokens amount tx-sender))
        
        (map-set pledge-history 
            (var-get pledge-id-tracker)
            {
                supporter: tx-sender,
                pledge-value: amount,
                block-timestamp: block-height,
                pass-id: (var-get pledge-id-tracker),
                creator-category: category
            }
        )
        
        (var-set pledge-id-tracker (+ (var-get pledge-id-tracker) u1))
        
        (if (is-eq (get support-count (get-supporter-data tx-sender)) u1)
            (var-set supporter-base (+ (var-get supporter-base) u1))
            true
        )
        
        (ok true)
    )
)

(define-public (collect-vip-reward)
    (let (
        (data (get-supporter-data tx-sender))
    )
    (begin
        (asserts! (not (var-get hub-halted)) ERR-HALTED)
        (asserts! (>= (get lifetime-pledges data) 
            (* (var-get min-pledge-amount) vip-multiplier)) 
            ERR-BALANCE-LOW)
        (asserts! (not (get vip-collected data)) ERR-REWARD-COLLECTED)
        
        (map-set supporter-profile 
            tx-sender
            (merge data { vip-collected: true })
        )
        
        (try! (ft-mint? loyalty-tokens 
            (/ (get lifetime-pledges data) loyalty-boost) 
            tx-sender))
        
        (ok true)
    ))
)

(define-public (set-min-pledge (new-minimum uint))
    (begin
        (asserts! (verify-owner) ERR-ACCESS-DENIED)
        (asserts! (> new-minimum u0) ERR-NO-AMOUNT)
        (var-set min-pledge-amount new-minimum)
        (ok true)
    )
)

(define-public (toggle-hub-status)
    (begin
        (asserts! (verify-owner) ERR-ACCESS-DENIED)
        (var-set hub-halted (not (var-get hub-halted)))
        (ok true)
    )
)

(define-public (withdraw-pledges (amount uint))
    (begin
        (asserts! (verify-owner) ERR-ACCESS-DENIED)
        (asserts! (> amount u0) ERR-NO-AMOUNT)
        (try! (as-contract (stx-transfer? amount tx-sender hub-owner)))
        (ok true)
    )
)

(define-read-only (get-supporter-info (patron principal))
    (match (map-get? supporter-profile patron)
        info (ok info)
        ERR-SUPPORTER-MISSING
    )
)

(define-read-only (get-pledge-details (id uint))
    (match (map-get? pledge-history id)
        details (ok details)
        ERR-SUPPORTER-MISSING
    )
)

(define-read-only (hub-statistics)
    (ok {
        total-support: (var-get total-pledges),
        active-supporters: (var-get supporter-base),
        minimum-pledge: (var-get min-pledge-amount),
        hub-status: (var-get hub-halted),
        pledge-sequence: (var-get pledge-id-tracker)
    })
)