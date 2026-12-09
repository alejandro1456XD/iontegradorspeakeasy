"use strict";
module.exports = {
  default: {
    paths: ["features/**/*.feature"],
    require: ["features/support/serenity.config.js", "features/step_definitions/**/*.js"],
    format: ["summary", "junit:bdd-results/cucumber-junit.xml", "@serenity-js/cucumber"],
    publishQuiet: true,
  },
};
