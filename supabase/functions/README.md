# Supabase Edge Functions

No Edge Function is required by the Stage 3 persistence boundary. Server-side application APIs remain the only approved caller of the service-role Runtime persistence RPC.

Any future Edge Function must be introduced in its owning stage with explicit authentication, authorization, idempotency, and deployment tests.
