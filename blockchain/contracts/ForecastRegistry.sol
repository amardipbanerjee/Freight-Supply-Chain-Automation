// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./interfaces/IRegistry.sol";

/// @title Forecast Registry
/// @notice Stores hash proofs of freight forwarder forecasts
contract ForecastRegistry {
    IRegistry public registry;
    address public owner;

    enum Role { None, Exporter, FreightForwarder, NVOCC, VOCC, Admin }

    struct Forecast {
        bytes32 hash;
        uint256 timestamp;
        address uploader;
    }

    mapping(bytes32 => Forecast) public forecasts;
    bytes32[] public forecastHashes;

    event ForecastPublished(bytes32 indexed hash, address indexed uploader, uint256 timestamp);

    modifier onlyFFOrAdmin() {
        uint8 r = registry.getRole(msg.sender);
        require(r == uint8(Role.FreightForwarder) || r == uint8(Role.Admin), "Not FF/Admin");
        _;
    }

    constructor(address _registry) {
        registry = IRegistry(_registry);
        owner = msg.sender;
    }

    function publishForecastHash(bytes32 _hash) external onlyFFOrAdmin {
        require(forecasts[_hash].timestamp == 0, "Forecast exists");
        forecasts[_hash] = Forecast(_hash, block.timestamp, msg.sender);
        forecastHashes.push(_hash);
        emit ForecastPublished(_hash, msg.sender, block.timestamp);
    }

    function getForecastCount() external view returns (uint256) {
        return forecastHashes.length;
    }
}
