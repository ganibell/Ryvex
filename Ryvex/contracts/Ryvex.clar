;; Ryvex: Cosmic Energy Crystallization Protocol
;; Galactic contract for forging stellar crystals backed by cosmic energy reserves

(define-constant cosmic-architect tx-sender)
(define-constant err-architect-only (err u300))
(define-constant err-energy-depleted (err u301))
(define-constant err-crystal-fragment (err u302))
(define-constant err-stellar-overflow (err u303))
(define-constant err-unknown-constellation (err u304))
(define-constant err-unstable-orbit (err u305))
(define-constant err-void-detected (err u306))
(define-constant err-access-restricted (err u307))
(define-constant err-starlight-faded (err u308))
(define-constant err-warp-drive-failure (err u309))
(define-constant err-station-lockdown (err u310))
(define-constant err-invalid-coordinates (err u311))
(define-constant err-command-deck-only (err u312))
(define-constant err-astro-navigator-only (err u313))
(define-constant err-solar-storm (err u314))
(define-constant err-hyperspace-cooldown (err u315))

;; Define minimum energy stabilization ratio (150%)
(define-constant min-energy-stability u150)

;; Define crystal formation parameters
(define-constant min-crystal-forge u100000000) ;; 1 STX
(define-constant max-crystal-forge u10000000000000) ;; 100,000 STX

;; Starlight sensor data freshness in cycles
(define-constant starlight-sensor-cycles u144) ;; ~24 hours

;; Galactic commission rates (basis points - 100 = 1%)
(define-data-var crystal-forging-tax uint u50) ;; 0.5% tax on forging
(define-data-var energy-extraction-tax uint u25) ;; 0.25% tax on extraction
(define-data-var solar-flare-penalty uint u500) ;; 5% penalty on solar flare

;; Galactic treasury tracking
(define-data-var total-galactic-tax uint u0)

;; Solar storm control
(define-data-var solar-storms-active bool false)

;; Command deck control
(define-map authorized-commanders 
  { commander: principal }
  { can-issue-orders: bool }
)

;; Astro-navigator control
(define-map authorized-navigators
  { navigator: principal }
  { can-chart-stars: bool }
)

;; Hyperspace travel cooldowns (in cycles)
(define-data-var energy-extraction-cooldown uint u10) ;; ~100 minutes

;; Define navigable star systems
(define-map star-systems
  { system-id: (string-ascii 10) }
  { 
    is-charted: bool,
    energy-precision: uint
  }
)

;; Define stellar energy readings
(define-map stellar-sensors
  { system-id: (string-ascii 10) }
  {
    energy-level: uint,
    last-scanned: uint,
    scanner-id: principal
  }
)

;; Track explorer expeditions
(define-map explorer-expeditions
  { explorer: principal, system-id: (string-ascii 10) }
  {
    energy-harvested: uint,
    crystals-forged: uint,
    expedition-launch: uint,
    last-dock: uint
  }
)

;; Keep track of system totals
(define-map system-totals
  { system-id: (string-ascii 10) }
  {
    total-energy: uint,
    total-crystals: uint
  }
)

;; Fleet command functions

;; Promote a commander
(define-public (promote-commander (commander principal))
  (begin
    (asserts! (is-eq tx-sender cosmic-architect) err-architect-only)
    (map-set authorized-commanders
      { commander: commander }
      { can-issue-orders: true }
    )
    (ok true)
  )
)

;; Demote a commander
(define-public (demote-commander (commander principal))
  (begin
    (asserts! (is-eq tx-sender cosmic-architect) err-architect-only)
    (map-delete authorized-commanders { commander: commander })
    (ok true)
  )
)

;; Commission a navigator
(define-public (commission-navigator (navigator principal))
  (begin
    (asserts! (is-eq tx-sender cosmic-architect) err-architect-only)
    (map-set authorized-navigators
      { navigator: navigator }
      { can-chart-stars: true }
    )
    (ok true)
  )
)

;; Decommission a navigator
(define-public (decommission-navigator (navigator principal))
  (begin
    (asserts! (is-eq tx-sender cosmic-architect) err-architect-only)
    (map-delete authorized-navigators { navigator: navigator })
    (ok true)
  )
)

;; Emergency solar storm protocol
(define-public (activate-storm-protocol (storm-active bool))
  (begin
    (asserts! (is-authorized-commander) err-command-deck-only)
    (var-set solar-storms-active storm-active)
    (ok storm-active)
  )
)

;; Update galactic taxation
(define-public (update-galactic-taxation (new-forging-tax uint) (new-extraction-tax uint) (new-flare-penalty uint))
  (begin
    (asserts! (is-authorized-commander) err-command-deck-only)
    ;; Validate tax ranges
    (asserts! (and (<= new-forging-tax u500) (<= new-extraction-tax u500)) err-invalid-coordinates)
    (asserts! (<= new-flare-penalty u1000) err-invalid-coordinates)
    
    (var-set crystal-forging-tax new-forging-tax)
    (var-set energy-extraction-tax new-extraction-tax)
    (var-set solar-flare-penalty new-flare-penalty)
    (ok true)
  )
)

;; Update hyperspace cooldown
(define-public (update-hyperspace-cooldown (new-cooldown-period uint))
  (begin
    (asserts! (is-authorized-commander) err-command-deck-only)
    (var-set energy-extraction-cooldown new-cooldown-period)
    (ok true)
  )
)

;; Withdraw galactic treasury
(define-public (withdraw-galactic-treasury (recipient principal))
  (let
    (
      (tax-amount (var-get total-galactic-tax))
    )
    (asserts! (is-eq tx-sender cosmic-architect) err-architect-only)
    (asserts! (> tax-amount u0) err-energy-depleted)
    
    ;; Reset treasury
    (var-set total-galactic-tax u0)
    
    ;; Transfer funds to recipient
    (try! (as-contract (stx-transfer? tax-amount (as-contract tx-sender) recipient)))
    
    (ok tax-amount)
  )
)

;; Chart new star systems
(define-public (chart-star-system (system-id (string-ascii 10)) (energy-precision uint))
  (begin
    (asserts! (is-eq tx-sender cosmic-architect) err-architect-only)
    (map-set star-systems
      { system-id: system-id }
      {
        is-charted: true,
        energy-precision: energy-precision
      }
    )
    (map-set system-totals
      { system-id: system-id }
      {
        total-energy: u0,
        total-crystals: u0
      }
    )
    (ok true)
  )
)

;; Update stellar sensor data
(define-public (update-stellar-sensors (system-id (string-ascii 10)) (energy-level uint))
  (let
    (
      (system-info (unwrap! (get-system-info system-id) err-unknown-constellation))
      (previous-scan (default-to 
                       { energy-level: u0, last-scanned: u0, scanner-id: cosmic-architect }
                       (map-get? stellar-sensors { system-id: system-id })))
    )
    ;; Check if navigator is authorized
    (asserts! (is-authorized-navigator) err-astro-navigator-only)
    (asserts! (is-eq (get is-charted system-info) true) err-unknown-constellation)
    
    ;; Update sensor readings
    (map-set stellar-sensors
      { system-id: system-id }
      {
        energy-level: energy-level,
        last-scanned: stacks-block-height,
        scanner-id: tx-sender
      }
    )
    
    (ok energy-level)
  )
)

;; Get stellar energy levels from sensors
(define-read-only (get-stellar-energy (system-id (string-ascii 10)))
  (let
    (
      (sensor-data (unwrap! (map-get? stellar-sensors { system-id: system-id }) err-unknown-constellation))
      (last-scanned (get last-scanned sensor-data))
      (data-age (- stacks-block-height last-scanned))
    )
    ;; Check if sensor data is fresh enough
    (asserts! (< data-age starlight-sensor-cycles) err-starlight-faded)
    
    (ok {
      energy-level: (get energy-level sensor-data),
      last-scanned: last-scanned
    })
  )
)

;; Helper to calculate galactic tax
(define-read-only (calculate-galactic-tax (amount uint) (tax-rate uint))
  (/ (* amount tax-rate) u10000)
)

;; Forge stellar crystals
(define-public (forge-stellar-crystals 
    (system-id (string-ascii 10)) 
    (energy-amount uint) 
    (crystal-amount uint))
  (let
    (
      (system-info (unwrap! (get-system-info system-id) err-unknown-constellation))
      (energy-result (unwrap! (get-stellar-energy system-id) err-unknown-constellation))
      (stellar-energy (get energy-level energy-result))
      (tax-amount (calculate-galactic-tax energy-amount (var-get crystal-forging-tax)))
      (net-energy (- energy-amount tax-amount))
      (energy-value (* net-energy u100000000))
      (crystal-value (* crystal-amount stellar-energy))
      (energy-stability-ratio (/ (* energy-value u100) crystal-value))
      (explorer-key { explorer: tx-sender, system-id: system-id })
      (system-key { system-id: system-id })
      (existing-totals (default-to { total-energy: u0, total-crystals: u0 } 
                      (map-get? system-totals system-key)))
      (existing-expedition (map-get? explorer-expeditions explorer-key))
    )
    ;; Check if solar storms are active
    (asserts! (not (var-get solar-storms-active)) err-solar-storm)
    
    ;; Check if crystal forging would be valid
    (asserts! (>= crystal-amount min-crystal-forge) err-crystal-fragment)
    (asserts! (<= crystal-amount max-crystal-forge) err-stellar-overflow)
    (asserts! (>= energy-stability-ratio min-energy-stability) err-energy-depleted)
    (asserts! (is-eq (get is-charted system-info) true) err-unknown-constellation)
    
    ;; Transfer energy from explorer to cosmic vault
    (try! (stx-transfer? energy-amount tx-sender (as-contract tx-sender)))
    
    ;; Update galactic tax
    (var-set total-galactic-tax (+ (var-get total-galactic-tax) tax-amount))
    
    ;; Create or update expedition
    (match existing-expedition
      existing-exp ;; Update existing expedition
      (map-set explorer-expeditions
        explorer-key
        {
          energy-harvested: (+ (get energy-harvested existing-exp) net-energy),
          crystals-forged: (+ (get crystals-forged existing-exp) crystal-amount),
          expedition-launch: (get expedition-launch existing-exp),
          last-dock: stacks-block-height
        }
      )
      ;; Create new expedition
      (map-set explorer-expeditions
        explorer-key
        {
          energy-harvested: net-energy,
          crystals-forged: crystal-amount,
          expedition-launch: stacks-block-height,
          last-dock: stacks-block-height
        }
      )
    )
    
    ;; Update system totals
    (map-set system-totals
      system-key
      {
        total-energy: (+ (get total-energy existing-totals) net-energy),
        total-crystals: (+ (get total-crystals existing-totals) crystal-amount)
      }
    )
    
    ;; Return success
    (ok crystal-amount)
  )
)

;; Add more energy to expedition
(define-public (harvest-more-energy (system-id (string-ascii 10)) (amount uint))
  (let
    (
      (explorer-key { explorer: tx-sender, system-id: system-id })
      (expedition (unwrap! (map-get? explorer-expeditions explorer-key) err-void-detected))
      (system-key { system-id: system-id })
      (existing-totals (default-to { total-energy: u0, total-crystals: u0 }
                      (map-get? system-totals system-key)))
      (new-energy-amount (+ (get energy-harvested expedition) amount))
    )
    ;; Check if solar storms are active
    (asserts! (not (var-get solar-storms-active)) err-solar-storm)
    
    ;; Transfer additional energy
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    ;; Update expedition
    (map-set explorer-expeditions
      explorer-key
      {
        energy-harvested: new-energy-amount,
        crystals-forged: (get crystals-forged expedition),
        expedition-launch: (get expedition-launch expedition),
        last-dock: stacks-block-height
      }
    )
    
    ;; Update system totals
    (map-set system-totals
      system-key
      {
        total-energy: (+ (get total-energy existing-totals) amount),
        total-crystals: (get total-crystals existing-totals)
      }
    )
    
    (ok new-energy-amount)
  )
)

;; Extract crystals and reclaim energy
(define-public (extract-cosmic-energy (system-id (string-ascii 10)) (crystal-amount uint))
  (let
    (
      (explorer-key { explorer: tx-sender, system-id: system-id })
      (expedition (unwrap! (map-get? explorer-expeditions explorer-key) err-void-detected))
      (system-key { system-id: system-id })
      (existing-totals (default-to { total-energy: u0, total-crystals: u0 }
                       (map-get? system-totals system-key)))
      (expedition-crystals (get crystals-forged expedition))
      (expedition-energy (get energy-harvested expedition))
      (last-dock (get last-dock expedition))
      (cycles-since-dock (- stacks-block-height last-dock))
    )
    ;; Check if solar storms are active
    (asserts! (not (var-get solar-storms-active)) err-solar-storm)
    
    ;; Check hyperspace cooldown
    (asserts! (>= cycles-since-dock (var-get energy-extraction-cooldown)) err-hyperspace-cooldown)
    
    ;; Check if explorer has enough crystals
    (asserts! (<= crystal-amount expedition-crystals) err-energy-depleted)
    
    ;; Calculate energy to return based on crystal proportion
    (let
      (
        (extraction-ratio (/ (* crystal-amount u100000000) expedition-crystals))
        (energy-to-return (/ (* expedition-energy extraction-ratio) u100000000))
        (tax-amount (calculate-galactic-tax energy-to-return (var-get energy-extraction-tax)))
        (net-energy-return (- energy-to-return tax-amount))
        (remaining-crystals (- expedition-crystals crystal-amount))
        (remaining-energy (- expedition-energy energy-to-return))
      )
      ;; Update galactic tax
      (var-set total-galactic-tax (+ (var-get total-galactic-tax) tax-amount))
      
      ;; If extracting all crystals, end the expedition
      (if (is-eq remaining-crystals u0)
        (begin
          (map-delete explorer-expeditions explorer-key)
          
          ;; Update system totals
          (map-set system-totals
            system-key
            {
              total-energy: (- (get total-energy existing-totals) expedition-energy),
              total-crystals: (- (get total-crystals existing-totals) expedition-crystals)
            }
          )
        )
        (begin
          ;; Update expedition with remaining amounts
          (map-set explorer-expeditions
            explorer-key
            {
              energy-harvested: remaining-energy,
              crystals-forged: remaining-crystals,
              expedition-launch: (get expedition-launch expedition),
              last-dock: stacks-block-height
            }
          )
          
          ;; Update system totals
          (map-set system-totals
            system-key
            {
              total-energy: (- (get total-energy existing-totals) energy-to-return),
              total-crystals: (- (get total-crystals existing-totals) crystal-amount)
            }
          )
        )
      )
      
      ;; Transfer energy back to explorer
      (try! (as-contract (stx-transfer? net-energy-return (as-contract tx-sender) tx-sender)))
      
      (ok {
        crystals-extracted: crystal-amount,
        energy-returned: net-energy-return,
        tax-paid: tax-amount
      })
    )
  )
)

;; Get energy stability ratio helper function
(define-read-only (calculate-energy-stability-ratio (energy-amount uint) (crystal-amount uint) (stellar-energy uint))
  (let
    (
      (energy-value (* energy-amount u100000000))
      (crystal-value (* crystal-amount stellar-energy))
    )
    (/ (* energy-value u100) crystal-value)
  )
)

;; Helper functions for internal authorization checks
(define-read-only (is-authorized-commander)
  (or 
    (is-eq tx-sender cosmic-architect)
    (is-some (map-get? authorized-commanders { commander: tx-sender }))
  )
)

(define-read-only (is-authorized-navigator)
  (or 
    (is-eq tx-sender cosmic-architect)
    (is-some (map-get? authorized-navigators { navigator: tx-sender }))
  )
)

;; Read-only functions for galactic interface
(define-read-only (get-expedition (explorer principal) (system-id (string-ascii 10)))
  (map-get? explorer-expeditions { explorer: explorer, system-id: system-id })
)

;; Get expedition info for an explorer
(define-read-only (get-expedition-details (explorer principal) (system-id (string-ascii 10)))
  (let
    (
      (expedition (unwrap! (map-get? explorer-expeditions { explorer: explorer, system-id: system-id }) err-void-detected))
    )
    (ok {
      energy-harvested: (get energy-harvested expedition),
      crystals-forged: (get crystals-forged expedition),
      expedition-launch: (get expedition-launch expedition),
      last-dock: (get last-dock expedition)
    })
  )
)

;; Public function to check energy stability ratio
(define-public (check-energy-stability-ratio (explorer principal) (system-id (string-ascii 10)))
  (let
    (
      (expedition (unwrap! (map-get? explorer-expeditions { explorer: explorer, system-id: system-id }) err-void-detected))
      (energy-result (unwrap! (get-stellar-energy system-id) err-unknown-constellation))
      (stellar-energy (get energy-level energy-result))
    )
    (ok (calculate-energy-stability-ratio 
          (get energy-harvested expedition) 
          (get crystals-forged expedition) 
          stellar-energy))
  )
)

(define-read-only (get-system-info (system-id (string-ascii 10)))
  (map-get? star-systems { system-id: system-id })
)

(define-read-only (get-system-stats (system-id (string-ascii 10)))
  (map-get? system-totals { system-id: system-id })
)

(define-read-only (get-stellar-sensor-data (system-id (string-ascii 10)))
  (map-get? stellar-sensors { system-id: system-id })
)

;; Galactic protocol info functions
(define-read-only (get-galactic-treasury)
  (var-get total-galactic-tax)
)

(define-read-only (get-tax-rates)
  {
    crystal-forging-tax: (var-get crystal-forging-tax),
    energy-extraction-tax: (var-get energy-extraction-tax),
    solar-flare-penalty: (var-get solar-flare-penalty)
  }
)

(define-read-only (get-cosmic-conditions)
  {
    solar-storms: (var-get solar-storms-active),
    min-energy-stability: min-energy-stability,
    energy-extraction-cooldown: (var-get energy-extraction-cooldown),
    starlight-sensor-cycles: starlight-sensor-cycles
  }
)