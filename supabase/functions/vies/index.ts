// Btw-nummer controleren bij VIES (Europese Commissie).
// De app kan VIES niet rechtstreeks aanroepen (de browser blokkeert dat), daarom gaat het via deze functie.
// Aanroep: GET /functions/v1/vies?vat=NL123456789B01
const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, apikey, content-type, x-client-info",
  "Access-Control-Allow-Methods": "GET, OPTIONS",
};
const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...CORS, "Content-Type": "application/json" } });

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: CORS });
  const vat = (new URL(req.url).searchParams.get("vat") || "").toUpperCase().replace(/[^A-Z0-9]/g, "");
  const m = /^([A-Z]{2})([A-Z0-9]{2,13})$/.exec(vat);
  if (!m) return json({ error: "FORMAT" }, 400);
  const cc = m[1] === "GR" ? "EL" : m[1];
  try {
    const r = await fetch(`https://ec.europa.eu/taxation_customs/vies/rest-api/ms/${cc}/vat/${m[2]}`, {
      headers: { Accept: "application/json" },
      signal: AbortSignal.timeout(12000),
    });
    const d = await r.json();
    const clean = (x: unknown) => (typeof x === "string" && x.trim() && x.trim() !== "---" ? x.trim() : "");
    if (d.userError && !["VALID", "INVALID"].includes(d.userError)) return json({ error: d.userError });
    return json({ valid: !!d.isValid, name: clean(d.name), address: clean(d.address), date: d.requestDate || "" });
  } catch (_e) {
    return json({ error: "UNAVAILABLE" });
  }
});
