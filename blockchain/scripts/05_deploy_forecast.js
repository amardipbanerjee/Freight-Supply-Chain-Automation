const hre = require("hardhat");
const fs = require("fs");
const path = require("path");
require("dotenv").config();

async function main() {
  const REGISTRY_ADDR = process.env.REGISTRY_ADDR;
  const ForecastRegistry = await hre.ethers.getContractFactory(
    "ForecastRegistry"
  );
  const forecast = await ForecastRegistry.deploy(REGISTRY_ADDR);
  await forecast.waitForDeployment();
  console.log("✅ ForecastRegistry deployed at:", await forecast.getAddress());

  // --- Append to .env ---
  function updateEnv(key, value) {
    const envPath = path.resolve(__dirname, "../.env");
    let content = "";
    if (fs.existsSync(envPath)) {
      content = fs.readFileSync(envPath, "utf8");
      const regex = new RegExp(`^${key}=.*$`, "m");
      if (regex.test(content)) {
        content = content.replace(regex, `${key}=${value}`);
      } else {
        content += `\n${key}=${value}`;
      }
    } else {
      content = `${key}=${value}`;
    }
    fs.writeFileSync(envPath, content);
    console.log(`✅ Updated ${key} in .env`);
  }

  updateEnv("FORECAST_CONTRACT_ADDR", await forecast.getAddress());
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
