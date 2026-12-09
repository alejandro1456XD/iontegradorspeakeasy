"use strict";
/* Utilidades compartidas por las pruebas de caja negra de Speakeasy Web. */

const LANG_KEY = "speakeasy_web_lang";
const META_KEY = "speakeasy_web_meta_v1";
const PROGRESS_KEY = {
  ja: "speakeasy_web_progress_v1",
  ko: "speakeasy_web_progress_v1_ko",
  zh: "speakeasy_web_progress_v1_zh"
};


async function seedStorage(page, { lang, progress, meta } = {}) {
  await page.addInitScript(
    ({ LANG_KEY, META_KEY, PROGRESS_KEY, lang, progress, meta }) => {
      if (lang) localStorage.setItem(LANG_KEY, lang);
      if (progress) localStorage.setItem(PROGRESS_KEY[lang || "ja"], JSON.stringify(progress));
      if (meta) localStorage.setItem(META_KEY, JSON.stringify(meta));
    },
    { LANG_KEY, META_KEY, PROGRESS_KEY, lang, progress, meta }
  );
}


async function gotoRoute(page, route, opts = {}) {
  await seedStorage(page, { lang: "ja", ...opts });
  await page.goto("/#" + route);
  await page.locator("#nav a").first().waitFor();
}


async function kanaMap(request, files, lang = "ja") {
  const charToRomaji = {};
  for (const f of files) {
    const res = await request.get(`/data/${lang}/kana/${f}.json`);
    const json = await res.json();
    for (const c of json.characters) charToRomaji[c.char] = c.romaji;
  }
  return { charToRomaji };
}

module.exports = { seedStorage, gotoRoute, kanaMap, LANG_KEY, META_KEY, PROGRESS_KEY };
