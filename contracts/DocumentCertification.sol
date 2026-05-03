// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract DocumentCertification {
    struct Document {
        bytes32 docHash;
        bytes signature;
        uint256 timestamp;
        string documentId;
        uint256 version;
        bytes32 previousHash;
        address issuer;
    }

    struct Issuer {
        string name;
        bool exists;
    }

    mapping(bytes32 => Document) public documents;
    mapping(string => uint256) public latestVersion;
    mapping(string => mapping(uint256 => bytes32)) public versionHash;
    mapping(address => Issuer) public issuers;

    event IssuerRegistered(address indexed issuer, string name);
    event DocumentCertified(
        bytes32 indexed docHash,
        string documentId,
        uint256 version,
        bytes32 previousHash,
        address indexed issuer,
        uint256 timestamp
    );

    modifier onlyRegisteredIssuer() {
        require(issuers[msg.sender].exists, "Not registered");
        _;
    }

    function registerIssuer(string memory _name) public {
        require(!issuers[msg.sender].exists, "Already registered");
        issuers[msg.sender] = Issuer(_name, true);
        emit IssuerRegistered(msg.sender, _name);
    }

    function certifyDocument(
        bytes32 _docHash,
        bytes memory _signature,
        string memory _documentId,
        uint256 _version,
        bytes32 _previousHash
    ) public onlyRegisteredIssuer {
        require(documents[_docHash].timestamp == 0, "Hash exists");
        
        if (_version > 1) {
            bytes32 prevHashStored = versionHash[_documentId][_version - 1];
            require(prevHashStored != bytes32(0), "Prev version missing");
            require(prevHashStored == _previousHash, "Prev hash mismatch");
        }

        Document storage doc = documents[_docHash];
        doc.docHash = _docHash;
        doc.signature = _signature;
        doc.timestamp = block.timestamp;
        doc.documentId = _documentId;
        doc.version = _version;
        doc.previousHash = _previousHash;
        doc.issuer = msg.sender;

        versionHash[_documentId][_version] = _docHash;
        latestVersion[_documentId] = _version;

        emit DocumentCertified(_docHash, _documentId, _version, _previousHash, msg.sender, block.timestamp);
    }

    function isAuthentic(bytes32 _docHash) public view returns (bool) {
        return documents[_docHash].timestamp != 0;
    }

    function getDocumentHistory(string memory _documentId) public view returns (bytes32[] memory) {
        uint256 last = latestVersion[_documentId];
        bytes32[] memory hashes = new bytes32[](last);
        for (uint256 i = 1; i <= last; i++) {
            hashes[i-1] = versionHash[_documentId][i];
        }
        return hashes;
    }
}