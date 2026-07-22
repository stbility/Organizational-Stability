const requiredPublic = {
  NEXT_PUBLIC_APP_URL: 'https://organizationalsyncstability.com',
  NEXT_PUBLIC_SUPABASE_URL: 'https://gjcrufvbypakgayvsjrj.supabase.co',
  SUPABASE_PROJECT_REF: 'gjcrufvbypakgayvsjrj',
};
for (const [key, expected] of Object.entries(requiredPublic)) {
  if (process.env[key] && process.env[key] !== expected) throw new Error(`${key} targets an unauthorized resource`);
}
console.log('Environment identity check passed.');
