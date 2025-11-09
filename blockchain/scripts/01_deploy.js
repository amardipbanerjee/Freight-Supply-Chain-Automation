const hre = require("hardhat");
const fs = require("fs");
const path = require("path");

async function main() {
  const Registry = await hre.ethers.getContractFactory("Registry");
  const registry = await Registry.deploy();

  // ⛔ registry.deployed() is v5-only
  await registry.waitForDeployment(); // ✅ Ethers v6

  console.log("✅ Registry deployed at:", await registry.getAddress());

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

  updateEnv("REGISTRY_ADDR", await registry.getAddress());
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
