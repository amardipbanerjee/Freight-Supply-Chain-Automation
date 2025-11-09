const hre = require("hardhat");
const fs = require("fs");
const path = require("path");
require("dotenv").config();

async function main() {
  console.log("Deployer:", (await hre.ethers.getSigners())[0].address);
  const REGISTRY_ADDR = process.env.REGISTRY_ADDR;

  // --- PortRegistry ---
  const PortRegistry = await hre.ethers.getContractFactory("PortRegistry");
  const portRegistry = await PortRegistry.deploy(REGISTRY_ADDR);
  await portRegistry.waitForDeployment();
  console.log("PortRegistry:", await portRegistry.getAddress());

  // --- DepotRegistry ---
  const DepotRegistry = await hre.ethers.getContractFactory("DepotRegistry");
  const depotRegistry = await DepotRegistry.deploy(REGISTRY_ADDR);
  await depotRegistry.waitForDeployment();
  console.log("DepotRegistry:", await depotRegistry.getAddress());

  // --- ContainerRegistry ---
  const ContainerRegistry = await hre.ethers.getContractFactory(
    "ContainerRegistry"
  );
  const containerRegistry = await ContainerRegistry.deploy(REGISTRY_ADDR);
  await containerRegistry.waitForDeployment();
  console.log("ContainerRegistry:", await containerRegistry.getAddress());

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

  updateEnv("PORT_REGISTRY_ADDR", await portRegistry.getAddress());
  updateEnv("DEPOT_REGISTRY_ADDR", await depotRegistry.getAddress());
  updateEnv("CONTAINER_REGISTRY_ADDR", await containerRegistry.getAddress());
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
