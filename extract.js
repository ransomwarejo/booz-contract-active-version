const fs = require("fs");
const path = require("path");

// chemin vers le JSON généré par Hardhat
const artifactPath = path.join(
  __dirname,
  "artifacts/contracts/DocumentCertification.sol/DocumentCertification.json"
);

const artifact = JSON.parse(fs.readFileSync(artifactPath, "utf8"));

// extraire ABI
fs.writeFileSync(
  "artifacts/contracts/DocumentCertification.sol/DocumentCertification.abi",
  JSON.stringify(artifact.abi, null, 2)
);

// extraire BYTECODE
fs.writeFileSync(
  "artifacts/contracts/DocumentCertification.sol/DocumentCertification.bin",
  artifact.bytecode.replace("0x", "") // important pour web3j
);

console.log("✅ ABI et BIN générés !");