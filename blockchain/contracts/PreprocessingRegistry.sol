// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./interfaces/IRegistry.sol";

/// @title Preprocessing Registry
/// @notice Stores hashes of preprocessed exporter datasets for model reproducibility
contract PreprocessingRegistry {
    IRegistry public registry;
    address public owner;

    enum Role { None, Exporter, FreightForwarder, NVOCC, VOCC, Admin }

    struct PreprocessRecord {
        bytes32 hash;
        uint256 timestamp;
        address uploader;
    }

    mapping(bytes32 => PreprocessRecord) public records;
    bytes32[] public recordHashes;

    event PreprocessPublished(bytes32 indexed hash, address indexed uploader, uint256 timestamp);

    modifier onlyExporterOrAdmin() {
        uint8 r = registry.getRole(msg.sender);
        require(r == uint8(Role.Exporter) || r == uint8(Role.Admin), "Not Exporter/Admin");
        _;
    }

    constructor(address _registry) {
        registry = IRegistry(_registry);
        owner = msg.sender;
    }

    function publishPreprocessingHash(bytes32 _hash) external onlyExporterOrAdmin {
        require(records[_hash].timestamp == 0, "Hash already exists");
        records[_hash] = PreprocessRecord(_hash, block.timestamp, msg.sender);
        recordHashes.push(_hash);
        emit PreprocessPublished(_hash, msg.sender, block.timestamp);
    }

    function getRecordCount() external view returns (uint256) {
        return recordHashes.length;
    }
}
