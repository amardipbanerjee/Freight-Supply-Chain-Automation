// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @notice Minimal interface to your existing Registry contract
interface IRegistry {
    function getRole(address _wallet) external view returns (uint8);
}
