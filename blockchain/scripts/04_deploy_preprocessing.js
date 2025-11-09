const hre = require("hardhat");
const fs = require("fs");
const path = require("path");
require("dotenv").config();

async function main() {
  const REGISTRY_ADDR = process.env.REGISTRY_ADDR;

  const PreprocessingRegistry = await hre.ethers.getContractFactory(
    "PreprocessingRegistry"
  );
  const preproc = await PreprocessingRegistry.deploy(REGISTRY_ADDR);
  await preproc.waitForDeployment();

  console.log(
    "✅ PreprocessingRegistry deployed at:",
    await preproc.getAddress()
  );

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

  updateEnv("PREPROCESSING_CONTRACT_ADDR", await preproc.getAddress());
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
