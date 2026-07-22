const required = ['SUPABASE_SECRET_KEY','STRIPE_SECRET_KEY','STRIPE_WEBHOOK_SECRET','RESEND_API_KEY','RESEND_WEBHOOK_SECRET','CRON_SECRET'];
const missing = required.filter((key) => !process.env[key]);
if (missing.length) throw new Error(`Missing production secrets: ${missing.join(', ')}`);
if (process.env.DRA_EXTERNAL_SIDE_EFFECTS !== 'true') throw new Error('Production side effects are not explicitly enabled.');
console.log('Production secret inventory passed.');
