// Edge Function Supabase "idees" : demande 3 recettes à Gemini.
// Secret à créer : GEMINI_API_KEY. Désactiver "Verify JWT" (le contrôle est fait ci-dessous).
const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};
const FAMILLE = 'famille@maison.local';
const reply = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...cors, 'Content-Type': 'application/json' } });

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors });
  const who = await fetch(`${Deno.env.get('SUPABASE_URL')}/auth/v1/user`, {
    headers: { Authorization: req.headers.get('Authorization') ?? '', apikey: req.headers.get('apikey') ?? '' },
  });
  if (!who.ok || (await who.json()).email !== FAMILLE) return reply({ error: 'non autorisé' }, 401);

  const { envie = '', connus = [], mois = '', express = true } = await req.json();
  const prompt = `Propose 3 recettes familiales salées (des plats), ${express ? 'express : prêtes en 30 minutes maximum au total' : 'sans limite de temps (mijotés et longues cuissons bienvenus)'}, en français, de saison (mois ${mois}, France).
Elles sont partagées avec un jeune enfant qui mange de tout : pas de sel ni de cube de bouillon pour l'enfant (saler les assiettes adultes à part), pas de fruits à coque entiers, d'œuf, de viande ou de poisson crus, de fromage au lait cru, d'alcool ni de piment ; préciser dans les étapes ce qu'il faut couper petit.
Demande : ${String(envie).slice(0, 300) || 'aucune contrainte'}. Évite ces plats déjà connus : ${[].concat(connus).join(', ').slice(0, 2000)}.
Quantités pour 2 adultes et 1 enfant. Réponds uniquement en JSON : [{"nom":"","ingredients":["200 g riz","2 carottes"],"etapes":"Temps total, puis une étape courte par ligne"}]. Ingrédients au format "quantité unité nom", unités g, kg, ml, cl, l, cs, cc ou aucune.`;

  const model = Deno.env.get('GEMINI_MODEL') ?? 'gemini-3.8-flash';
  const r = await fetch(`https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'x-goog-api-key': Deno.env.get('GEMINI_API_KEY') ?? '' },
    body: JSON.stringify({ contents: [{ parts: [{ text: prompt }] }], generationConfig: { responseMimeType: 'application/json' } }),
  });
  if (!r.ok) { console.error(await r.text()); return reply({ error: 'Gemini' }, r.status === 429 ? 429 : 502); }
  try {
    const out = await r.json();
    return reply(JSON.parse(out.candidates[0].content.parts.map((p: { text?: string }) => p.text ?? '').join('')));
  } catch (e) { console.error(e); return reply({ error: 'réponse illisible' }, 502); }
});
