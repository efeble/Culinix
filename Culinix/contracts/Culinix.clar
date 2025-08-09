;; Culinix Smart Contract
;; Enhanced with input validation and safety checks

(define-constant HEAD-CHEF tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u1))
(define-constant ERR-INVALID-CHEF (err u2))
(define-constant ERR-INSUFFICIENT-STARS (err u3))
(define-constant ERR-RECIPE-NOT-FOUND (err u4))
(define-constant ERR-CERTIFICATE-EXISTS (err u5))
(define-constant ERR-CERTIFICATE-NOT-FOUND (err u6))
(define-constant ERR-INVALID-INPUT (err u7))

;; Helper functions for input validation
(define-private (is-valid-recipe-id (id uint))
  (< id u1000000))

(define-private (is-valid-difficulty (difficulty uint))
  (and (> difficulty u0) (< difficulty u100)))

(define-private (is-valid-mastery-level (level uint))
  (<= level u100))

(define-private (is-valid-certificate-name (name (string-ascii 100)))
  (and (> (len name) u0) (<= (len name) u100)))

(define-private (is-valid-skills-description (description (string-ascii 255)))
  (and (> (len description) u0) (<= (len description) u255)))

;; Simplified chef name validation
(define-private (is-valid-chef-name (chef-name (string-ascii 50)))
  (and 
    (> (len chef-name) u2)  ;; Minimum 3 characters
    (<= (len chef-name) u50)  ;; Maximum 50 characters
  ))

;; Data Maps
(define-map chef-profiles 
  principal 
  {
    chef-name: (string-ascii 50),
    total-stars: uint,
    culinary-rank: uint,
    recipes-mastered: uint
  })

(define-map recipe-mastery 
  { chef: principal, recipe-id: uint }
  {
    current-difficulty: uint,
    mastery-level: uint,
    perfected: bool
  })

(define-map culinary-certificates 
  { chef: principal, certificate-id: uint }
  {
    certificate-name: (string-ascii 100),
    skills-description: (string-ascii 255),
    star-value: uint,
    awarded-at: uint
  })

(define-map flavor-tokens 
  principal 
  uint)

;; Helper function to check if certificate exists
(define-private (certificate-exists? (chef principal) (certificate-id uint))
  (is-some (map-get? culinary-certificates { chef: chef, certificate-id: certificate-id })))

;; Public functions
(define-public (enroll-chef (chef-name (string-ascii 50)))
  (begin
    (asserts! (is-valid-chef-name chef-name) ERR-INVALID-INPUT)
    (asserts! (is-none (map-get? chef-profiles tx-sender)) ERR-INVALID-CHEF)
    
    (map-set chef-profiles 
      tx-sender 
      {
        chef-name: chef-name,
        total-stars: u0,
        culinary-rank: u1,
        recipes-mastered: u0
      })
    (ok true)))

(define-public (update-recipe-mastery 
  (recipe-id uint) 
  (current-difficulty uint) 
  (mastery-level uint))
  (let 
    ((chef-profile (unwrap! 
      (map-get? chef-profiles tx-sender) 
      ERR-INVALID-CHEF)))
    
    (asserts! (is-valid-recipe-id recipe-id) ERR-INVALID-INPUT)
    (asserts! (is-valid-difficulty current-difficulty) ERR-INVALID-INPUT)
    (asserts! (is-valid-mastery-level mastery-level) ERR-INVALID-INPUT)
    
    (map-set recipe-mastery 
      { chef: tx-sender, recipe-id: recipe-id }
      {
        current-difficulty: current-difficulty,
        mastery-level: mastery-level,
        perfected: (is-eq mastery-level u100)
      })
    
    (map-set chef-profiles 
      tx-sender 
      (merge chef-profile { 
        recipes-mastered: (+ (get recipes-mastered chef-profile) u1) 
      }))
    
    (ok true)))

(define-public (award-certificate 
  (certificate-id uint) 
  (certificate-name (string-ascii 100)) 
  (skills-description (string-ascii 255)) 
  (star-value uint))
  (let 
    ((chef-profile (unwrap! 
      (map-get? chef-profiles tx-sender) 
      ERR-INVALID-CHEF)))
    
    (asserts! (is-valid-certificate-name certificate-name) ERR-INVALID-INPUT)
    (asserts! (is-valid-skills-description skills-description) ERR-INVALID-INPUT)
    (asserts! (> star-value u0) ERR-INVALID-INPUT)
    (asserts! 
      (not (certificate-exists? tx-sender certificate-id)) 
      ERR-CERTIFICATE-EXISTS)
    
    (map-set culinary-certificates 
      { chef: tx-sender, certificate-id: certificate-id }
      {
        certificate-name: certificate-name,
        skills-description: skills-description,
        star-value: star-value,
        awarded-at: stacks-block-height
      })
    
    (map-set chef-profiles 
      tx-sender 
      (merge chef-profile { 
        total-stars: (+ (get total-stars chef-profile) star-value) 
      }))
    
    (ok true)))

(define-public (admin-reset-chef-progress (chef principal))
  (begin
    (asserts! (is-eq tx-sender HEAD-CHEF) ERR-NOT-AUTHORIZED)
    (asserts! 
      (is-some (map-get? chef-profiles chef)) 
      ERR-INVALID-CHEF)
    
    (map-delete chef-profiles chef)
    (ok true)))

(define-public (mint-flavor-tokens (amount uint))
  (begin
    (asserts! (> amount u0) ERR-INVALID-INPUT)
    
    (let 
      ((current-balance (default-to u0 (map-get? flavor-tokens tx-sender))))
      (map-set flavor-tokens 
        tx-sender 
        (+ current-balance amount))
      (ok true))))

;; Read-only functions
(define-read-only (get-chef-profile (chef principal))
  (map-get? chef-profiles chef))

(define-read-only (get-recipe-progress (chef principal) (recipe-id uint))
  (map-get? recipe-mastery { chef: chef, recipe-id: recipe-id }))

(define-read-only (get-chef-certificates (chef principal))
  (begin
    (list 
      (map-get? culinary-certificates { chef: chef, certificate-id: u1 })
      (map-get? culinary-certificates { chef: chef, certificate-id: u2 })
      (map-get? culinary-certificates { chef: chef, certificate-id: u3 })
      (map-get? culinary-certificates { chef: chef, certificate-id: u4 })
      (map-get? culinary-certificates { chef: chef, certificate-id: u5 }))))

(define-read-only (get-flavor-token-balance (chef principal))
  (default-to u0 (map-get? flavor-tokens chef)))