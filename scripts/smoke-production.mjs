const response = await fetch('https://organizationalsyncstability.com/api/health');
if (!response.ok) throw new Error(`Production health failed: ${response.status}`);
console.log(await response.text());
