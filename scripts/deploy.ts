import { viem } from "hardhat";
import { parseGwei } from "viem";

async function main() {
  console.log("🚀 Déploiement en cours sur Amoy...");
  
  const [deployer] = await viem.getWalletClients();
  const publicClient = await viem.getPublicClient();
  const address = deployer.account.address;
  
  const balance = await publicClient.getBalance({ address });
  console.log(`📡 Compte: ${address}`);
  console.log(`💰 Balance: ${Number(balance) / 1e18} MATIC`);

  // Frais pour Amoy (30 gwei est une bonne base)
  const priorityFee = parseGwei('30'); 

  try {
    // Note : On retire "account" d'ici, il est déjà inclus dans le deployer par défaut
    const contract = await viem.deployContract("DocumentCertification", [], {
      maxPriorityFeePerGas: priorityFee,
      maxFeePerGas: priorityFee * 2n,
    });

    console.log("\n✅ Contrat déployé !");
    console.log("📍 Adresse:", contract.address);
    console.log("🔗 Explorer:", `https://polygonscan.com{contract.address}`);
  } catch (error) {
    console.error("❌ Le déploiement a échoué.");
    throw error;
  }
}

main().catch((error) => {
  console.error("❌ Erreur détaillée:", error);
  process.exitCode = 1;
});
