# System Architecture

Next.js is the presentation and API runtime. Supabase owns Auth, PostgreSQL, RLS and private report storage. Stripe owns payment state; signed Vercel webhooks translate it into versioned entitlements. Resend owns delivery; signed events update delivery history. No provider may calculate or redefine canonical results.
