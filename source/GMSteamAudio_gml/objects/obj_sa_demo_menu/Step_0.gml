// number keys open a page
for (var _i = 0; _i < min(9, array_length(pages)); _i++)
{
    if (keyboard_check_pressed(ord(string(_i + 1))) && global.sa_ok) open(pages[_i][1]);
}
