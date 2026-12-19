rule auth_variable {
    env e;
    address a;
    address b;
    // the cast should replicate `abi.encodePacked`
    bytes32 aHash = keccak256( // hash
                        to_bytes20( // 20 byte array
                            assert_uint160( // 20 byte uint
                                assert_uint256( // 32 byte uint
                                    to_bytes32( // 32 byte array
                                        e.msg.sender
                                    )
                                )
                            )
                        )
                    );
    require aHash == currentContract.aHash;
    assert (a == b) == auth(e, b);
}