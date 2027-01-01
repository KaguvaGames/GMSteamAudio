/// The small scenes of scr_sa_scenes, one at a time: global.sa_page says which. With GMSA_SHOW=clip-... it makes a film instead
film = global.sa_clip != "" ? new SaFilm(global.sa_clip) : undefined;
scene = undefined;
pixels = 0;         // how wide the picture is drawn (0: not measured yet)
if (is_undefined(film)) switch (global.sa_page)
{
    case "church": scene = new SaChurch(); break;
    case "horn": scene = new SaHorn(); break;
    case "forest": scene = new SaForest(); break;
    default: scene = new SaBee();
}
