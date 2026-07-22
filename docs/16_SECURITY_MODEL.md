# Security Model

All public-schema tables use RLS. Browser clients receive publishable keys only. Authorization uses memberships and server-controlled app metadata, never editable user metadata. Webhook signatures, CSRF-safe redirects, strict ownership checks, private Storage and immutable audits are mandatory.
