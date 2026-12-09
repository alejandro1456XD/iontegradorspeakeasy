"use strict";
const { configure } = require("@serenity-js/core");
const { BeforeAll } = require("@cucumber/cucumber");

BeforeAll(async function () {
  configure({
    crew: [
      ["@serenity-js/console-reporter", { theme: "auto" }],
      [
        "@serenity-js/html-reporter",
        {
          outputDirectory: "./reports/serenity-js",
          title: "Speakeasy Web - Pruebas BDD",
        },
      ],
    ],
  });
});
