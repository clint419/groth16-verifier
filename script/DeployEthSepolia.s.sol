// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/MainVerifier.sol";
import "../src/gnark/Groth16Verifier.sol";
import "../src/sp1/Groth16Verifier.sol" as SP1;
import "../src/risc0/Groth16Verifier.sol" as Risc0;
import "../src/adapters/GnarkVerifierAdapter.sol";
import "../src/adapters/SP1VerifierAdapter.sol";
import "../src/adapters/Risc0VerifierAdapter.sol";

contract DeployEthSepolia is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        vm.startBroadcast(deployerPrivateKey);

        // Deploy Gnark verifier and adapter
        Groth16Verifier gnarkVerifier = new Groth16Verifier();
        GnarkVerifierAdapter gnarkAdapter = new GnarkVerifierAdapter(address(gnarkVerifier));

        // Deploy SP1 verifier and adapter
        SP1.Verifier sp1Verifier = new SP1.Verifier();
        SP1VerifierAdapter sp1Adapter = new SP1VerifierAdapter(address(sp1Verifier));

        // Deploy Risc0 verifier and adapter
        Risc0.Groth16Verifier risc0Verifier = new Risc0.Groth16Verifier();
        Risc0VerifierAdapter risc0Adapter = new Risc0VerifierAdapter(address(risc0Verifier));

        // Deploy MainVerifier (default: Gnark adapter)
        MainVerifier mainVerifier = new MainVerifier(address(gnarkAdapter));

        vm.stopBroadcast();

        console.log("=== Deployed Contracts ===");
        console.log("Groth16Verifier (gnark):", address(gnarkVerifier));
        console.log("Groth16Verifier (sp1):  ", address(sp1Verifier));
        console.log("Groth16Verifier (risc0):", address(risc0Verifier));
        console.log("GnarkVerifierAdapter:    ", address(gnarkAdapter));
        console.log("SP1VerifierAdapter:     ", address(sp1Adapter));
        console.log("Risc0VerifierAdapter:   ", address(risc0Adapter));
        console.log("MainVerifier:           ", address(mainVerifier));
        console.log("==========================");
        console.log("Deployer:                ", deployer);
    }
}
