// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./interfaces/IRegistry.sol";

/// @title Booking Registry
/// @notice Allows Freight Forwarders (or Admin) to publish booking proposal hashes for audit
contract BookingRegistry {
    IRegistry public registry;
    address public owner;
    bytes32[] public bookingHashes;

    enum Role { None, Exporter, FreightForwarder, NVOCC, VOCC, Admin }

    event BookingPublished(bytes32 indexed hash, address indexed uploader, uint256 timestamp);

    modifier onlyFFOrAdmin() {
        uint8 r = registry.getRole(msg.sender);
        require(r == uint8(Role.FreightForwarder) || r == uint8(Role.Admin), "Not FF/Admin");
        _;
    }

    constructor(address _registry) {
        registry = IRegistry(_registry);
        owner = msg.sender;
    }

    function publishBookingHash(bytes32 _hash) external onlyFFOrAdmin {
        require(_hash != bytes32(0), "Invalid hash");
        // allow multiple different bookings; duplicate prevention optional
        bookingHashes.push(_hash);
        emit BookingPublished(_hash, msg.sender, block.timestamp);
    }

    function getBookingCount() external view returns (uint256) {
        return bookingHashes.length;
    }

    function getBookingHash(uint256 idx) external view returns (bytes32) {
        require(idx < bookingHashes.length, "Out of range");
        return bookingHashes[idx];
    }
}
