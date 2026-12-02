/// @custom:ghost

bool oldO = false;
bool oldX = false;
bool problem = false;

function checkBoard() public returns (uint8 circles, uint8 crosses) {
    uint8 o = 0;
    uint8 x = 0;
    for(uint8 i = 0; i<9; i++) {
        if(board[i] == 1) o++;
        if(board[i] == 2) x++;
    }
    return(o,x);
}

/// @custom:preghost function playCircl
(uint8 preo, uint8 prex) = checkBoard();
bool newO = false;
bool newX = false;

/// @custom:postghost function playCircl
(uint8 posto, uint8 postx) = checkBoard();
newO = posto > preo;
newX = postx > prex;
problem = newO && oldO || newX && oldX;
oldO = newO;
oldX = newX;

/// @custom:preghost function playCross
(uint8 preo, uint8 prex) = checkBoard();
bool newO = false;
bool newX = false;

/// @custom:postghost function playCross
(uint8 posto, uint8 postx) = checkBoard();
newO = posto > preo;
newX = postx > prex;
problem = newO && oldO || newX && oldX;
oldO = newO;
oldX = newX;

/// @custom:invariant
function invariant() public {
    assert(!problem);
}
