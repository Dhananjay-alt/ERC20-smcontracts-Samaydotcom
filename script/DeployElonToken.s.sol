//SPDX-License_Identifier: MIT

pragma solidity ^0.8.18;

import { Script } from "forge-std/Script.sol";
import { ElonToken } from "../src/ElonToken.sol";

contract DeployElonToken is Script {
    uint256 constant INITIAL_SUPPLY = 1000 ether;
    function run() external returns (ElonToken) {
        vm.startBroadcast();
        ElonToken elonToken = new ElonToken(INITIAL_SUPPLY);
        vm.stopBroadcast();
        return elonToken;
    }
}