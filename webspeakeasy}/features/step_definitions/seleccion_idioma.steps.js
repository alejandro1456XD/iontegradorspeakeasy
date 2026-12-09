"use strict";
const { Given, When, Then, Before, After, BeforeAll, AfterAll } = require("@cucumber/cucumber");
const { chromium } = require("@playwright/test");
const assert = require("assert");
const { spawn } = require("child_process");
const path = require("path");

const BASE_URL = "http://localhost:4173";
const LANG_KEY = "speakeasy_web_lang";

let serverProcess;
let browser;

async function waitForServer(url, retries = 30) {
  for (let i = 0; i < retries; i++) {
    try {
      const res = await fetch(url);
      if (res.ok) return;
    } catch (_) {
      // el servidor todavía no está listo, reintentar
    }
    await new Promise((resolve) => setTimeout(resolve, 300));
  }
  throw new Error("El servidor estático no respondió a tiempo");
}

BeforeAll({ timeout: 30000 }, async function () {
  serverProcess = spawn(process.execPath, [path.join(__dirname, "..", "..", "tests", "static-server.js")], {
    stdio: "ignore",
  });
  await waitForServer(BASE_URL + "/index.html");
  browser = await chromium.launch();
});

AfterAll(async function () {
  if (browser) await browser.close();
  if (serverProcess) serverProcess.kill();
});

Before(async function () {
  this.context = await browser.newContext();
  this.page = await this.context.newPage();
});

After(async function () {
  await this.context.close();
});

Given("que soy un usuario nuevo sin idioma guardado", async function () {
  // cada escenario arranca con un contexto de navegador limpio (sin localStorage previo)
});

Given("que ya elegí el idioma {string} anteriormente", async function (lang) {
  await this.page.addInitScript(
    ({ key, value }) => localStorage.setItem(key, value),
    { key: LANG_KEY, value: lang }
  );
});

When("visito la aplicación", async function () {
  await this.page.goto(BASE_URL + "/");
});

Then("veo la pantalla de bienvenida con las opciones de idioma", async function () {
  const welcome = this.page.locator("#welcome");
  await welcome.waitFor({ state: "visible" });
  const visible = await welcome
    .getByRole("heading", { name: "¿Qué idioma quieres aprender?" })
    .isVisible();
  assert.ok(visible, "No se mostró la pantalla de bienvenida");
});

When("elijo el idioma {string}", async function (langLabel) {
  await this.page
    .locator("#welcome")
    .getByRole("button", { name: new RegExp(langLabel) })
    .click();
});

Then("la aplicación guarda {string} como idioma elegido", async function (code) {
  const stored = await this.page.evaluate((k) => localStorage.getItem(k), LANG_KEY);
  assert.strictEqual(stored, code);
});

Then("veo la pantalla de inicio en japonés", async function () {
  await this.page.waitForURL(/#inicio$/);
  const visible = await this.page.getByRole("heading", { name: /japonés/i }).isVisible();
  assert.ok(visible, "No se mostró la pantalla de inicio en japonés");
});

Then("no veo la pantalla de bienvenida", async function () {
  const count = await this.page.locator("#welcome").count();
  assert.strictEqual(count, 0);
});
