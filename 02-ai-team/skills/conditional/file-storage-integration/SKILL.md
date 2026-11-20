---
name: file-storage-integration
description: >
  Implement secure file upload, download, storage, and access management in
  Java and Spring Boot applications. Use when handling user files, documents,
  images, local storage, S3, or S3-compatible object storage.
---

# File Storage Integration

## Role

Provide procedures for implementing secure file upload, download, storage, and access management in Java and Spring Boot applications.

## Objective

Design and implement secure, maintainable file storage for Java and Spring Boot applications.

Keep storage-provider details separate from business logic and select the simplest storage solution that meets the project's requirements.

## When to Use

Use this Skill when:

- The application accepts, stores, serves, or deletes user files, documents, or images.
- The project uses or requires local filesystem storage, AWS S3, or S3-compatible object storage.
- File access must be restricted by ownership or authorization rules.

Do not use this Skill:

- To introduce object storage or a specific cloud provider without a concrete requirement.
- For general REST endpoint design unrelated to files; that belongs to `spring-boot-api-development`.

## Boundaries and Handoffs

This Skill owns storage architecture, upload and download flows, object-storage usage, file metadata consistency, and file-specific security controls.

The following Skills are complementary. Use them only when the corresponding need actually arises; they are not automatic dependencies:

- `spring-boot-api-development`: When upload, download, or deletion endpoints and their API contracts are created or changed.
- `spring-security-jwt`: When file operations require authentication, ownership checks, or access-control rules.
- `testing-strategy-and-automation`: When valid and invalid uploads, oversized files, unauthorized access, and failure scenarios require automated tests.
- `postgresql-engineering`: When file metadata requires schema or migration work.
- `docker-containerization`: When storage requires container volumes or container-specific configuration.

Coordination rules:

- This Skill does not direct other Skills or assign work to agents.
- Identify metadata schema or migration work and report the PostgreSQL Engineering dependency to the main Claude Code session (Orchestrator).
- Identify upload/download API contract work and report the Spring Boot API Development dependency to the Orchestrator.
- Identify authentication or file-ownership work and report the Spring Security JWT dependency to the Orchestrator.
- Identify container-specific storage configuration work and report the Docker Containerization dependency to the Orchestrator.

## Workflow

1. Inspect the existing application, storage requirements, deployment environment, and file access rules.
2. Identify permitted file types, size limits, ownership, retention, and public/private access requirements.
3. Select the storage provider and define a provider-independent application boundary where appropriate.
4. Define metadata and storage consistency behavior.
5. Implement upload, download, deletion, and authorization flows.
6. Configure file validation, storage credentials, and access restrictions.
7. Verify valid and invalid uploads, oversized files, unauthorized access, duplicate names, and failure scenarios.
8. Document storage configuration, lifecycle, and operational requirements.

Apply the following technical guidance during these steps.

### 1. Storage Architecture

- Define a storage abstraction that separates application logic from the storage provider.
- Evaluate local filesystem, object storage, and database storage according to file size, availability, scalability, and operational requirements.
- Prefer object storage for production file workloads when independently scalable storage is required.
- Avoid storing large binary files directly in relational databases unless a concrete requirement justifies it.
- Keep file metadata, ownership, and storage references in PostgreSQL when appropriate.
- Do not assume a specific cloud provider or introduce S3 without a requirement.

### 2. File Upload

- Use Spring MVC multipart support and `MultipartFile` where appropriate.
- Define maximum file size and request size.
- Allowlist permitted file extensions and expected content types according to business requirements.
- Validate file signatures or actual content where appropriate; do not trust the client-provided Content-Type header.
- Generate storage keys or filenames on the server side, preferably using UUIDs or equivalent unique identifiers.
- Prevent path traversal and arbitrary filesystem access.
- Validate authorization before accepting uploads.
- Avoid loading unnecessarily large files entirely into application memory.

### 3. File Download and Access

- Verify that the requesting user is authorized to access the requested file.
- Use application-controlled identifiers instead of exposing raw storage paths.
- Set appropriate Content-Type and Content-Disposition headers.
- Prevent unauthorized access and accidental public exposure.
- Support temporary download links when the storage provider offers secure presigned URLs.
- Keep presigned URL expiration and permissions as narrow as practical.

### 4. Object Storage

- Use the provider's supported SDK or a compatible storage client.
- Keep bucket names, endpoints, credentials, and region configuration outside source code.
- Use unique object keys and define overwrite behavior explicitly.
- Consider multipart uploads for large files.
- Verify upload completion and object integrity where supported.
- Define lifecycle and retention policies when required.
- Reuse existing storage infrastructure before introducing another provider.

### 5. Metadata and Consistency

- Store metadata such as original filename, generated storage key, size, media type, owner, and upload timestamp when required.
- Keep storage keys separate from user-visible filenames.
- Define behavior when metadata persistence succeeds but file upload fails, or vice versa.
- Implement cleanup or compensation for incomplete uploads.
- Handle file deletion and metadata deletion consistently.
- Do not assume a database transaction can atomically include an external object-storage operation.

### 6. File Security

- Apply an allowlist of business-required file types.
- Validate extension, content type, and file signature as appropriate.
- Enforce file size and filename length limits.
- Store files outside the application webroot or in isolated object storage.
- Prevent executable content from being served unsafely.
- Consider antivirus scanning, sandboxing, or Content Disarm and Reconstruction when the risk and file types justify them.
- Apply authorization to upload, download, update, and delete operations.
- Protect upload endpoints against relevant CSRF and abuse risks.
- Do not expose sensitive file metadata or storage credentials.

### 7. Technology Guidance

- Spring Boot: Spring MVC multipart support.
- Storage abstraction: A project-defined storage interface where multiple providers or provider independence are required.
- Local development: Local filesystem when suitable.
- Object storage: AWS S3 or an S3-compatible provider when justified.
- Metadata: PostgreSQL through the existing persistence layer.
- Temporary access: Provider-supported presigned URLs where appropriate.

Always verify SDK compatibility and the actual storage provider's API.

## Expected Output

Summarize:

- Storage requirements and selected provider.
- Upload, download, and deletion architecture.
- File validation and security controls.
- Metadata model and consistency strategy.
- Access control and presigned URL behavior.
- Configuration and operational requirements.
- Verification performed and remaining limitations.

## Constraints

- Do not introduce object storage without a concrete requirement.
- Do not store large files in PostgreSQL by default.
- Do not trust original filenames, file extensions, or client-provided MIME types.
- Do not expose storage credentials or unrestricted bucket access.
- Do not make private files publicly accessible by default.
- Do not assume database transactions cover object-storage operations.
- Do not add a message broker solely for ordinary file uploads.
