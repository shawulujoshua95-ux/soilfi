;; title: SoilFi - Soil Quality Token System
;; version: 1.0.0
;; summary: A decentralized system for incentivizing sustainable soil management
;; description: This contract manages soil quality verification, carbon credits,
;;              and rewards for sustainable farming practices through tokenization.

;; ==================================================
;; ERROR CONSTANTS
;; ==================================================

(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-INVALID-AMOUNT (err u101))
(define-constant ERR-INSUFFICIENT-BALANCE (err u102))
(define-constant ERR-ALREADY-REGISTERED (err u103))
(define-constant ERR-NOT-REGISTERED (err u104))
(define-constant ERR-INVALID-COORDINATES (err u105))
(define-constant ERR-ASSESSMENT-NOT-FOUND (err u106))
(define-constant ERR-ASSESSMENT-EXPIRED (err u107))
(define-constant ERR-INVALID-SCORE (err u108))
(define-constant ERR-REWARD-ALREADY-CLAIMED (err u109))
(define-constant ERR-INSUFFICIENT-STAKE (err u110))

;; ==================================================
;; CONTRACT CONSTANTS
;; ==================================================

(define-constant CONTRACT-OWNER tx-sender)
(define-constant TOKEN-NAME "SoilFi Token")
(define-constant TOKEN-SYMBOL "SOIL")
(define-constant TOKEN-DECIMALS u6)
(define-constant INITIAL-SUPPLY u1000000000000) ;; 1M tokens with 6 decimals
(define-constant MIN-STAKE-AMOUNT u10000) ;; Minimum stake for verifier
(define-constant ASSESSMENT-VALIDITY-PERIOD u144) ;; ~24 hours in blocks
(define-constant BASE-REWARD-RATE u100) ;; Base reward per quality point
(define-constant CARBON-CREDIT-MULTIPLIER u50) ;; Multiplier for carbon credits

;; ==================================================
;; DATA VARIABLES
;; ==================================================

(define-data-var total-supply uint INITIAL-SUPPLY)
(define-data-var contract-owner principal CONTRACT-OWNER)
(define-data-var next-farm-id uint u1)
(define-data-var next-assessment-id uint u1)
(define-data-var total-carbon-credits uint u0)
(define-data-var reward-pool uint u0)

;; ==================================================
;; DATA MAPS
;; ==================================================

;; Token balances
(define-map token-balances principal uint)

;; Farm registration and details
(define-map farms 
  uint 
  {
    owner: principal,
    location: {latitude: int, longitude: int},
    area-hectares: uint,
    registration-block: uint,
    active: bool,
    total-assessments: uint,
    average-score: uint,
    carbon-credits-earned: uint
  }
)

;; Principal to farm ID mapping
(define-map farm-owners principal uint)

;; Soil quality assessments
(define-map assessments 
  uint 
  {
    farm-id: uint,
    verifier: principal,
    assessment-block: uint,
    ph-level: uint, ;; pH * 100 for precision
    organic-matter: uint, ;; Percentage * 100
    nitrogen-level: uint, ;; PPM
    phosphorus-level: uint, ;; PPM
    potassium-level: uint, ;; PPM
    carbon-content: uint, ;; Percentage * 100
    quality-score: uint, ;; 0-100
    verified: bool,
    reward-claimed: bool
  }
)

;; Verifier registry and staking
(define-map verifiers 
  principal 
  {
    registered: bool,
    stake-amount: uint,
    reputation-score: uint,
    total-verifications: uint,
    registration-block: uint
  }
)

;; Carbon credit marketplace
(define-map carbon-credits 
  uint 
  {
    farm-id: uint,
    credits-available: uint,
    price-per-credit: uint,
    assessment-id: uint,
    created-block: uint
  }
)

;; Reward claims tracking
(define-map reward-claims 
  {farm-id: uint, assessment-id: uint} 
  {claimed: bool, amount: uint, claim-block: uint}
)

;; ==================================================
;; PRIVATE FUNCTIONS
;; ==================================================

(define-private (calculate-quality-score 
    (ph uint) 
    (organic-matter uint) 
    (nitrogen uint) 
    (phosphorus uint) 
    (potassium uint) 
    (carbon uint)
  )
  (let (
    ;; Optimal ranges (scaled by 100)
    (ph-score (if (and (>= ph u600) (<= ph u750)) 
                  u20 
                  (if (and (>= ph u550) (<= ph u800)) u15 u10)))
    (om-score (if (>= organic-matter u300) u20 
                  (/ (* organic-matter u20) u300)))
    (n-score (if (and (>= nitrogen u20) (<= nitrogen u50)) u20 
                 (if (and (>= nitrogen u10) (<= nitrogen u70)) u15 u10)))
    (p-score (if (and (>= phosphorus u15) (<= phosphorus u40)) u20 
                 (if (and (>= phosphorus u8) (<= phosphorus u60)) u15 u10)))
    (k-score (if (and (>= potassium u150) (<= potassium u300)) u10 
                 (if (and (>= potassium u100) (<= potassium u400)) u8 u5)))
    (c-score (if (>= carbon u200) u10 (/ (* carbon u10) u200)))
  )
    (+ ph-score om-score n-score p-score k-score c-score)
  )
)

(define-private (calculate-carbon-credits (quality-score uint) (area-hectares uint))
  ;; Carbon credits based on quality score and farm area
  (/ (* quality-score area-hectares CARBON-CREDIT-MULTIPLIER) u100)
)

(define-private (calculate-reward-amount (quality-score uint) (area-hectares uint))
  ;; Base reward calculation
  (* quality-score area-hectares BASE-REWARD-RATE)
)

(define-private (is-assessment-valid (assessment-block uint))
  (<= (- stacks-block-height assessment-block) ASSESSMENT-VALIDITY-PERIOD)
)

;; ==================================================
;; READ-ONLY FUNCTIONS
;; ==================================================

(define-read-only (get-token-info)
  {
    name: TOKEN-NAME,
    symbol: TOKEN-SYMBOL,
    decimals: TOKEN-DECIMALS,
    total-supply: (var-get total-supply)
  }
)

(define-read-only (get-balance (account principal))
  (default-to u0 (map-get? token-balances account))
)

(define-read-only (get-farm-info (farm-id uint))
  (map-get? farms farm-id)
)

(define-read-only (get-farm-by-owner (owner principal))
  (match (map-get? farm-owners owner)
    farm-id (get-farm-info farm-id)
    none
  )
)

(define-read-only (get-assessment-info (assessment-id uint))
  (map-get? assessments assessment-id)
)

(define-read-only (get-verifier-info (verifier principal))
  (map-get? verifiers verifier)
)

(define-read-only (get-carbon-credits (farm-id uint))
  (map-get? carbon-credits farm-id)
)

(define-read-only (get-reward-claim-status (farm-id uint) (assessment-id uint))
  (map-get? reward-claims {farm-id: farm-id, assessment-id: assessment-id})
)

(define-read-only (get-contract-stats)
  {
    total-farms: (- (var-get next-farm-id) u1),
    total-assessments: (- (var-get next-assessment-id) u1),
    total-carbon-credits: (var-get total-carbon-credits),
    reward-pool: (var-get reward-pool)
  }
)

;; ==================================================
;; PUBLIC FUNCTIONS - TOKEN OPERATIONS
;; ==================================================

(define-public (transfer (amount uint) (sender principal) (recipient principal))
  (let (
    (sender-balance (get-balance sender))
  )
    (asserts! (>= sender-balance amount) ERR-INSUFFICIENT-BALANCE)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    
    (map-set token-balances sender (- sender-balance amount))
    (map-set token-balances recipient (+ (get-balance recipient) amount))
    (ok true)
  )
)

(define-public (mint-tokens (recipient principal) (amount uint))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-UNAUTHORIZED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    
    (map-set token-balances recipient (+ (get-balance recipient) amount))
    (var-set total-supply (+ (var-get total-supply) amount))
    (ok true)
  )
)

;; ==================================================
;; PUBLIC FUNCTIONS - FARM MANAGEMENT
;; ==================================================

(define-public (register-farm 
    (latitude int) 
    (longitude int) 
    (area-hectares uint)
  )
  (let (
    (farm-id (var-get next-farm-id))
    (existing-farm (map-get? farm-owners tx-sender))
  )
    (asserts! (is-none existing-farm) ERR-ALREADY-REGISTERED)
    (asserts! (and (>= latitude (- 90000000)) (<= latitude 90000000)) ERR-INVALID-COORDINATES)
    (asserts! (and (>= longitude (- 180000000)) (<= longitude 180000000)) ERR-INVALID-COORDINATES)
    (asserts! (> area-hectares u0) ERR-INVALID-AMOUNT)
    
    (map-set farms farm-id {
      owner: tx-sender,
      location: {latitude: latitude, longitude: longitude},
      area-hectares: area-hectares,
      registration-block: stacks-block-height,
      active: true,
      total-assessments: u0,
      average-score: u0,
      carbon-credits-earned: u0
    })
    
    (map-set farm-owners tx-sender farm-id)
    (var-set next-farm-id (+ farm-id u1))
    
    ;; Give initial tokens to new farm owner
    (map-set token-balances tx-sender (+ (get-balance tx-sender) u10000))
    
    (ok farm-id)
  )
)

;; ==================================================
;; PUBLIC FUNCTIONS - VERIFIER MANAGEMENT
;; ==================================================

(define-public (register-verifier (stake-amount uint))
  (let (
    (existing-verifier (map-get? verifiers tx-sender))
    (current-balance (get-balance tx-sender))
  )
    (asserts! (is-none existing-verifier) ERR-ALREADY-REGISTERED)
    (asserts! (>= stake-amount MIN-STAKE-AMOUNT) ERR-INSUFFICIENT-STAKE)
    (asserts! (>= current-balance stake-amount) ERR-INSUFFICIENT-BALANCE)
    
    ;; Lock stake tokens
    (map-set token-balances tx-sender (- current-balance stake-amount))
    
    (map-set verifiers tx-sender {
      registered: true,
      stake-amount: stake-amount,
      reputation-score: u50, ;; Start with neutral reputation
      total-verifications: u0,
      registration-block: stacks-block-height
    })
    
    (ok true)
  )
)

;; ==================================================
;; PUBLIC FUNCTIONS - SOIL ASSESSMENT
;; ==================================================

(define-public (submit-soil-assessment 
    (farm-id uint)
    (ph-level uint)
    (organic-matter uint)
    (nitrogen-level uint)
    (phosphorus-level uint)
    (potassium-level uint)
    (carbon-content uint)
  )
  (let (
    (assessment-id (var-get next-assessment-id))
    (farm-data (unwrap! (map-get? farms farm-id) ERR-NOT-REGISTERED))
    (verifier-data (unwrap! (map-get? verifiers tx-sender) ERR-UNAUTHORIZED))
    (quality-score (calculate-quality-score ph-level organic-matter nitrogen-level phosphorus-level potassium-level carbon-content))
  )
    (asserts! (get registered verifier-data) ERR-UNAUTHORIZED)
    (asserts! (get active farm-data) ERR-NOT-REGISTERED)
    (asserts! (<= quality-score u100) ERR-INVALID-SCORE)
    
    ;; Create assessment record
    (map-set assessments assessment-id {
      farm-id: farm-id,
      verifier: tx-sender,
      assessment-block: stacks-block-height,
      ph-level: ph-level,
      organic-matter: organic-matter,
      nitrogen-level: nitrogen-level,
      phosphorus-level: phosphorus-level,
      potassium-level: potassium-level,
      carbon-content: carbon-content,
      quality-score: quality-score,
      verified: true,
      reward-claimed: false
    })
    
    ;; Update farm statistics
    (let (
      (total-assessments (+ (get total-assessments farm-data) u1))
      (new-average (/ (+ (* (get average-score farm-data) (get total-assessments farm-data)) quality-score) total-assessments))
    )
      (map-set farms farm-id (merge farm-data {
        total-assessments: total-assessments,
        average-score: new-average
      }))
    )
    
    ;; Update verifier statistics
    (map-set verifiers tx-sender (merge verifier-data {
      total-verifications: (+ (get total-verifications verifier-data) u1),
      reputation-score: (if (<= (+ (get reputation-score verifier-data) u1) u100) 
                           (+ (get reputation-score verifier-data) u1) 
                           u100)
    }))
    
    (var-set next-assessment-id (+ assessment-id u1))
    
    (ok assessment-id)
  )
)

;; ==================================================
;; PUBLIC FUNCTIONS - REWARDS & CARBON CREDITS
;; ==================================================

(define-public (claim-sustainability-reward (farm-id uint) (assessment-id uint))
  (let (
    (farm-data (unwrap! (map-get? farms farm-id) ERR-NOT-REGISTERED))
    (assessment-data (unwrap! (map-get? assessments assessment-id) ERR-ASSESSMENT-NOT-FOUND))
    (existing-claim (map-get? reward-claims {farm-id: farm-id, assessment-id: assessment-id}))
  )
    (asserts! (is-eq tx-sender (get owner farm-data)) ERR-UNAUTHORIZED)
    (asserts! (is-eq farm-id (get farm-id assessment-data)) ERR-ASSESSMENT-NOT-FOUND)
    (asserts! (is-assessment-valid (get assessment-block assessment-data)) ERR-ASSESSMENT-EXPIRED)
    (asserts! (is-none existing-claim) ERR-REWARD-ALREADY-CLAIMED)
    (asserts! (not (get reward-claimed assessment-data)) ERR-REWARD-ALREADY-CLAIMED)
    
    (let (
      (quality-score (get quality-score assessment-data))
      (area-hectares (get area-hectares farm-data))
      (reward-amount (calculate-reward-amount quality-score area-hectares))
      (credits-earned (calculate-carbon-credits quality-score area-hectares))
    )
      ;; Award tokens
      (map-set token-balances tx-sender (+ (get-balance tx-sender) reward-amount))
      
      ;; Issue carbon credits
      (map-set carbon-credits farm-id {
        farm-id: farm-id,
        credits-available: credits-earned,
        price-per-credit: u1000, ;; Default price
        assessment-id: assessment-id,
        created-block: stacks-block-height
      })
      
      ;; Update farm carbon credits
      (map-set farms farm-id (merge farm-data {
        carbon-credits-earned: (+ (get carbon-credits-earned farm-data) credits-earned)
      }))
      
      ;; Mark assessment as claimed
      (map-set assessments assessment-id (merge assessment-data {reward-claimed: true}))
      
      ;; Record claim
      (map-set reward-claims {farm-id: farm-id, assessment-id: assessment-id} {
        claimed: true,
        amount: reward-amount,
        claim-block: stacks-block-height
      })
      
      ;; Update global stats
      (var-set total-carbon-credits (+ (var-get total-carbon-credits) credits-earned))
      
      (ok {reward-amount: reward-amount, carbon-credits: credits-earned})
    )
  )
)

(define-public (set-carbon-credit-price (farm-id uint) (price-per-credit uint))
  (let (
    (farm-data (unwrap! (map-get? farms farm-id) ERR-NOT-REGISTERED))
    (credits-data (unwrap! (map-get? carbon-credits farm-id) ERR-NOT-REGISTERED))
  )
    (asserts! (is-eq tx-sender (get owner farm-data)) ERR-UNAUTHORIZED)
    (asserts! (> price-per-credit u0) ERR-INVALID-AMOUNT)
    
    (map-set carbon-credits farm-id (merge credits-data {
      price-per-credit: price-per-credit
    }))
    
    (ok true)
  )
)

;; ==================================================
;; INITIALIZATION
;; ==================================================

;; Initialize contract owner balance
(map-set token-balances CONTRACT-OWNER INITIAL-SUPPLY)
(var-set reward-pool (/ INITIAL-SUPPLY u10)) ;; 10% for rewards
