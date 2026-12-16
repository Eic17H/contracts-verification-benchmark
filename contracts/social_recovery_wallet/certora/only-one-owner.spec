rule only_one_owner {
    env e1;
    env e2;
    require e1.msg.sender != e2.msg.sender ;
    address a1;
    address a2;
    bytes b1;
    bytes b2;
    executeExternalTx(e1, a1, b1);
    executeExternalTx(e2, a2, b2);
    assert(false);
}