const hre = require("hardhat");
const fs = require("fs");
const path = require("path");
require("dotenv").config();

async function main() {
  const REGISTRY_ADDR = process.env.REGISTRY_ADDR;

  const Allocation = await hre.ethers.getContractFactory("AllocationRegistry");
  const alloc = await Allocation.deploy(REGISTRY_ADDR);
  await alloc.waitForDeployment();
  console.log("AllocationRegistry deployed at:", await alloc.getAddress());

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

  updateEnv("ALLOCATION_REGISTRY_ADDR", await alloc.getAddress());
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
