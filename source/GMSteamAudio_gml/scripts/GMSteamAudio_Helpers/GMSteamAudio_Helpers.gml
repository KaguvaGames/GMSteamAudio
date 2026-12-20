// GMSteamAudio: the part of the extension that is written in GML. Keep this script with the extension.

/// @desc The last error as text ("" when the last call worked).
/// @returns {String}
function steam_audio_last_error()
{
    if (!extension_exists("GMSteamAudio")) return "GMSteamAudio does not run on this platform";
    if (!__GMSteamAudio_is_available()) return "The GMSteamAudio library can't be loaded: GMSteamAudio or phonon (Steam Audio) is missing beside the game, or the system blocked it";
    return __steam_audio_last_error();
}

/// @desc A mesh for the sound simulation from a vertex buffer that is drawn as pr_trianglelist. Works with a frozen one only
/// where GameMaker can read it back: create the mesh before vertex_freeze.
/// @param {Id.VertexBuffer} _vertex_buffer
/// @param {Real} _stride           bytes of one vertex (vertex_format_get_info(format).stride)
/// @param {Real} _position_offset  bytes from the start of a vertex to its x, y, z (0 when the format starts with vertex_format_add_position_3d)
/// @param {Real} _material         a SteamAudioMaterial, or a handle from steam_audio_material_create
/// @returns {Real} the mesh, or a negative SteamAudioError
function steam_audio_mesh_create_vertex_buffer(_vertex_buffer, _stride, _position_offset, _material)
{
    var _count = vertex_get_number(_vertex_buffer);
    if (_count < 3) return SteamAudioError.InvalidArgument;
    var _buffer = buffer_create_from_vertex_buffer(_vertex_buffer, buffer_fixed, 1);
    if (!buffer_exists(_buffer)) return SteamAudioError.InvalidArgument;
    var _mesh = steam_audio_mesh_create_buffer(_buffer, 0, _count, _stride, _position_offset, _material);
    buffer_delete(_buffer);
    return _mesh;
}
