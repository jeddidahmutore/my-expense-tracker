// Takes phone sized screenshots of the pages reachable without an account.
// Usage: node tool/screenshots.mjs http://localhost:8080 docs/screenshots
import { chromium } from "playwright";

const [base, out] = process.argv.slice(2);
const browser = await chromium.launch();
const context = await browser.newContext({ viewport: { width: 412, height: 915 }, deviceScaleFactor: 2 });
const page = await context.newPage();

await page.goto(`${base}/`, { waitUntil: "networkidle" });
await page.waitForTimeout(5000);
await page.screenshot({ path: `${out}/01_login.png` });
console.log("saved 01_login");

// Turn on Flutter's semantics tree so text can be found and tapped.
await page.evaluate(() => {
  const el = document.querySelector("flt-semantics-placeholder");
  if (el) el.click();
});
await page.waitForTimeout(1500);
try {
  await page.getByText("Sign Up", { exact: true }).first().click({ timeout: 10000 });
} catch (e) {
  console.log("semantics click failed, falling back to coordinates:", e.message);
  await page.mouse.click(Number(process.env.SIGNUP_X || 250), Number(process.env.SIGNUP_Y || 640));
}
await page.waitForTimeout(3000);
await page.screenshot({ path: `${out}/02_sign_up.png` });
console.log("saved 02_sign_up");

await browser.close();
