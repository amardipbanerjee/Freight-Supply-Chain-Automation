// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./interfaces/IRegistry.sol";

/// @title Allocation Registry
/// @notice Anchors allocation plan hashes from NVOCC optimization runs
contract AllocationRegistry {
    IRegistry public registry;
    address public owner;

    enum Role { None, Exporter, FreightForwarder, NVOCC, VOCC, Admin }

    struct AllocationRecord {
        bytes32 planHash;
        uint256 timestamp;
        address uploader;
    }

    AllocationRecord[] public records;

    event PlanPublished(bytes32 indexed planHash, address indexed uploader, uint256 timestamp);

    modifier onlyNVOCCOrAdmin() {
        uint8 r = registry.getRole(msg.sender);
        require(r == uint8(Role.NVOCC) || r == uint8(Role.Admin), "Not NVOCC/Admin");
        _;
    }

    constructor(address _registry) {
        registry = IRegistry(_registry);
        owner = msg.sender;
    }

    function publishPlanHash(bytes32 _hash) external onlyNVOCCOrAdmin {
        require(_hash != bytes32(0), "Invalid hash");
        records.push(AllocationRecord(_hash, block.timestamp, msg.sender));
        emit PlanPublished(_hash, msg.sender, block.timestamp);
    }

    function getRecordCount() external view returns (uint256) {
        return records.length;
    }

    function getRecord(uint256 idx) external view returns (bytes32, uint256, address) {
        require(idx < records.length, "Index out of range");
        AllocationRecord storage r = records[idx];
        return (r.planHash, r.timestamp, r.uploader);
    }
}
