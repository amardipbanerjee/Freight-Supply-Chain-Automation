// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./interfaces/IRegistry.sol";

/// @title Exporter Data Registry
/// @notice Anchors weekly exporter dataset hashes for audit & traceability
contract ExporterData {
    IRegistry public registry;
    address public owner;

    enum Role { None, Exporter, FreightForwarder, NVOCC, VOCC, Admin }

    struct Dataset {
        bytes32 hash;
        uint256 timestamp;
        address uploader;
    }

    mapping(bytes32 => Dataset) public datasets;
    bytes32[] public datasetHashes;

    event DatasetPublished(bytes32 indexed hash, address indexed uploader, uint256 timestamp);

    modifier onlyExporterOrAdmin() {
        uint8 r = registry.getRole(msg.sender);
        require(r == uint8(Role.Exporter) || r == uint8(Role.Admin), "Not Exporter/Admin");
        _;
    }

    constructor(address _registry) {
        registry = IRegistry(_registry);
        owner = msg.sender;
    }

    function publishDatasetHash(bytes32 _hash) external onlyExporterOrAdmin {
        require(datasets[_hash].timestamp == 0, "Dataset already exists");
        datasets[_hash] = Dataset(_hash, block.timestamp, msg.sender);
        datasetHashes.push(_hash);
        emit DatasetPublished(_hash, msg.sender, block.timestamp);
    }

    function getDatasetCount() external view returns (uint256) {
        return datasetHashes.length;
    }
}
