# DocumentChain

A decentralized document management and verification system built on Stacks blockchain, providing immutable document tracking secured by Bitcoin's proof-of-work.

## Overview

DocumentChain enables secure, transparent management of digital documents with blockchain-verified authenticity. Organizations and individuals can upload, track, and verify documents with complete revision history and tamper-proof records, ensuring document integrity and compliance.

## Features

- **Document Registry**: Upload and track documents with cryptographic hashes
- **Signer Management**: Transfer document signing authority with full audit trail
- **Lifecycle Tracking**: Monitor documents through their complete lifecycle
- **Revision History**: Immutable record of all document changes and updates
- **Editor Authorization**: Grant collaborative editing permissions securely
- **File Location Tracking**: Maintain document storage metadata

## Document Lifecycle

- **DRAFT** (0): Document is in draft state and being prepared
- **PUBLISHED** (1): Document has been finalized and published
- **AMENDED** (2): Document has been modified or updated
- **ARCHIVED** (3): Document has been retired or superseded

## Smart Contract Functions

### Public Functions

#### `upload-document`
Register a new document in the blockchain vault.

```clarity
(upload-document 
    (document-hash (string-ascii 100)) 
    (file-location (string-ascii 100)) 
    (document-type (string-ascii 100)))
```

**Parameters:**
- `document-hash`: Cryptographic hash of the document (SHA-256, MD5, etc.)
- `file-location`: Storage location or URI
- `document-type`: Document category (contract, policy, certificate, etc.)

**Returns:** Document ID (uint)

#### `update-document-lifecycle`
Change the lifecycle stage of a document.

```clarity
(update-document-lifecycle 
    (document-id uint) 
    (new-lifecycle uint) 
    (edit-location (string-ascii 100)) 
    (change-summary (string-ascii 256)))
```

**Access:** Current signer or authorized editor

#### `transfer-document`
Transfer signing authority to a new principal.

```clarity
(transfer-document 
    (document-id uint) 
    (new-signer principal) 
    (edit-location (string-ascii 100)) 
    (change-summary (string-ascii 256)))
```

**Access:** Current signer or authorized editor

#### `grant-editor`
Authorize a principal to edit documents.

```clarity
(grant-editor (editor principal))
```

#### `revoke-editor`
Remove editing permissions from a principal.

```clarity
(revoke-editor (editor principal))
```

### Read-Only Functions

#### `retrieve-document`
Get complete document information.

```clarity
(retrieve-document (document-id uint))
```

#### `retrieve-revision`
Get specific revision history entry.

```clarity
(retrieve-revision (document-id uint) (revision-id uint))
```

#### `retrieve-revision-count`
Get total number of revisions for a document.

```clarity
(retrieve-revision-count (document-id uint))
```

#### `check-editor-access`
Verify if an editor has access permissions.

```clarity
(check-editor-access (editor principal) (creator principal))
```

## Use Cases

- **Legal Contracts**: Verify contract authenticity and track amendments
- **Academic Records**: Maintain tamper-proof transcripts and certificates
- **Compliance Documents**: Track policy updates and regulatory filings
- **Intellectual Property**: Timestamp creative works and inventions
- **Medical Records**: Secure patient documents with audit trails
- **Government Records**: Public document transparency and verification

## Error Codes

- `u100`: Owner-only operation
- `u101`: Document not found
- `u102`: Unauthorized access
- `u103`: Document already exists
- `u104`: Invalid lifecycle value

## Security Considerations

- All document actions are permanently recorded on the blockchain
- Only current signers and authorized editors can modify documents
- Creator information preserved for editor authorization
- Document hashes enable verification of content integrity
- Gas fees in STX required for all state-changing operations

## Architecture

DocumentChain uses an efficient data structure:
- **document-vault**: Core document metadata storage
- **revision-history**: Detailed change tracking
- **revision-counter**: Efficient revision counting
- **authorized-editors**: Editor permission management

## Document Verification

DocumentChain enables document verification by:
- Storing cryptographic hashes on the blockchain
- Maintaining immutable revision history
- Recording timestamps for all changes
- Tracking authorized signers and editors
- Providing proof of existence at specific block heights

## Integration

DocumentChain can integrate with:
- Document management systems (DMS)
- Cloud storage providers (IPFS, AWS S3, etc.)
- Digital signature platforms
- Compliance management software
- Enterprise content management systems

## Best Practices

- Always store document hashes, never full document content
- Use IPFS or similar decentralized storage for actual files
- Maintain off-chain backups of documents
- Regularly verify document hashes against stored versions
- Implement proper access control for sensitive documents
