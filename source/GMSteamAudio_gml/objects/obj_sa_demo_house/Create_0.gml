/// A house seen from above: walk the fox through it and hear what it hears
film = global.sa_show ? new SaHouseFilm() : undefined;
house = new SaHouse(global.sa_show);
if (!global.sa_show) house.play();
began = false;
autotest_t = 0;
// how many pixels the picture is wide: less where the graphics card is slow (0: not measured yet). The button "Sharper" changes it
pixels = global.sa_show ? 1280 : 0;
