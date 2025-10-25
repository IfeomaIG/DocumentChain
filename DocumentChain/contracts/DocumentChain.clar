;; DocumentChain - Blockchain Document Management System
;; A decentralized document verification platform secured by Bitcoin through Stacks

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-document-not-found (err u101))
(define-constant err-unauthorized-access (err u102))
(define-constant err-document-exists (err u103))
(define-constant err-invalid-lifecycle (err u104))

;; Data Variables
(define-data-var document-counter uint u0)

;; Document Lifecycle Options
(define-constant LIFECYCLE-DRAFT u0)
(define-constant LIFECYCLE-PUBLISHED u1)
(define-constant LIFECYCLE-AMENDED u2)
(define-constant LIFECYCLE-ARCHIVED u3)

;; Data Maps
(define-map document-vault
    { document-id: uint }
    {
        document-hash: (string-ascii 100),
        creator: principal,
        current-signer: principal,
        lifecycle: uint,
        created-at: uint,
        modified-at: uint,
        file-location: (string-ascii 100),
        document-type: (string-ascii 100)
    }
)

(define-map revision-history
    { document-id: uint, revision-id: uint }
    {
        editor: principal,
        lifecycle: uint,
        edit-location: (string-ascii 100),
        edited-at: uint,
        change-summary: (string-ascii 256)
    }
)

(define-map revision-counter
    { document-id: uint }
    { total-revisions: uint }
)

(define-map authorized-editors
    { editor: principal, creator: principal }
    { has-access: bool }
)

;; Read-only functions
(define-read-only (retrieve-document (document-id uint))
    (map-get? document-vault { document-id: document-id })
)

(define-read-only (retrieve-revision (document-id uint) (revision-id uint))
    (map-get? revision-history { document-id: document-id, revision-id: revision-id })
)

(define-read-only (retrieve-revision-count (document-id uint))
    (default-to { total-revisions: u0 } (map-get? revision-counter { document-id: document-id }))
)

(define-read-only (check-editor-access (editor principal) (creator principal))
    (default-to false (get has-access (map-get? authorized-editors { editor: editor, creator: creator })))
)

;; Private functions
(define-private (log-revision (document-id uint))
    (let
        (
            (current-count (get total-revisions (retrieve-revision-count document-id)))
            (next-count (+ current-count u1))
        )
        (map-set revision-counter
            { document-id: document-id }
            { total-revisions: next-count }
        )
        next-count
    )
)

;; Public functions
(define-public (upload-document (document-hash (string-ascii 100)) (file-location (string-ascii 100)) (document-type (string-ascii 100)))
    (let
        (
            (document-id (var-get document-counter))
        )
        ;; Create document vault entry
        (map-set document-vault
            { document-id: document-id }
            {
                document-hash: document-hash,
                creator: tx-sender,
                current-signer: tx-sender,
                lifecycle: LIFECYCLE-DRAFT,
                created-at: burn-block-height,
                modified-at: burn-block-height,
                file-location: file-location,
                document-type: document-type
            }
        )
        ;; Initialize revision counter
        (map-set revision-counter
            { document-id: document-id }
            { total-revisions: u0 }
        )
        ;; Log initial revision
        (map-set revision-history
            { document-id: document-id, revision-id: u0 }
            {
                editor: tx-sender,
                lifecycle: LIFECYCLE-DRAFT,
                edit-location: file-location,
                edited-at: burn-block-height,
                change-summary: "Document uploaded and initialized in vault"
            }
        )
        ;; Increment revision counter
        (log-revision document-id)
        ;; Increment document counter
        (var-set document-counter (+ document-id u1))
        (ok document-id)
    )
)

(define-public (update-document-lifecycle (document-id uint) (new-lifecycle uint) (edit-location (string-ascii 100)) (change-summary (string-ascii 256)))
    (let
        (
            (document-info (unwrap! (retrieve-document document-id) err-document-not-found))
            (next-revision (get total-revisions (retrieve-revision-count document-id)))
        )
        ;; Check if caller is current signer or authorized editor
        (asserts! (or 
            (is-eq tx-sender (get current-signer document-info))
            (check-editor-access tx-sender (get creator document-info))
        ) err-unauthorized-access)
        
        ;; Validate lifecycle
        (asserts! (<= new-lifecycle LIFECYCLE-ARCHIVED) err-invalid-lifecycle)
        
        ;; Update document vault
        (map-set document-vault
            { document-id: document-id }
            (merge document-info {
                lifecycle: new-lifecycle,
                modified-at: burn-block-height
            })
        )
        
        ;; Add revision history entry
        (map-set revision-history
            { document-id: document-id, revision-id: next-revision }
            {
                editor: tx-sender,
                lifecycle: new-lifecycle,
                edit-location: edit-location,
                edited-at: burn-block-height,
                change-summary: change-summary
            }
        )
        
        ;; Log revision
        (log-revision document-id)
        (ok true)
    )
)

(define-public (transfer-document (document-id uint) (new-signer principal) (edit-location (string-ascii 100)) (change-summary (string-ascii 256)))
    (let
        (
            (document-info (unwrap! (retrieve-document document-id) err-document-not-found))
            (next-revision (get total-revisions (retrieve-revision-count document-id)))
        )
        ;; Check if caller is current signer or authorized editor
        (asserts! (or 
            (is-eq tx-sender (get current-signer document-info))
            (check-editor-access tx-sender (get creator document-info))
        ) err-unauthorized-access)
        
        ;; Update document signer
        (map-set document-vault
            { document-id: document-id }
            (merge document-info {
                current-signer: new-signer,
                modified-at: burn-block-height,
                lifecycle: LIFECYCLE-AMENDED
            })
        )
        
        ;; Add revision history entry
        (map-set revision-history
            { document-id: document-id, revision-id: next-revision }
            {
                editor: new-signer,
                lifecycle: LIFECYCLE-AMENDED,
                edit-location: edit-location,
                edited-at: burn-block-height,
                change-summary: change-summary
            }
        )
        
        ;; Log revision
        (log-revision document-id)
        (ok true)
    )
)

(define-public (grant-editor (editor principal))
    (begin
        (map-set authorized-editors
            { editor: editor, creator: tx-sender }
            { has-access: true }
        )
        (ok true)
    )
)

(define-public (revoke-editor (editor principal))
    (begin
        (map-set authorized-editors
            { editor: editor, creator: tx-sender }
            { has-access: false }
        )
        (ok true)
    )
)