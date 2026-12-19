rule auth {
    address a;
    address b;
    env e;
    set(e, a);
    assert (a == b) == auth(e, b);
}