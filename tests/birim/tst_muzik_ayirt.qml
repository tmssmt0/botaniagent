import QtQuick
import QtTest
import "muzik.js" as M

TestCase {
    name: "muzikAyirt"
    function p(desk, ident, track, len, url) { return { desk: desk, ident: ident, track: track, artist: "x", length: len * 1000000, url: url || "" }; }
    function test_uygulamalar() {
        verify(M.muzikMu(p("spotify", "Spotify", "Song", 240)));
        verify(!M.muzikMu(p("spotify", "Spotify", "Podcast bolumu", 3000)));      // 50 dk: podcast
        verify(!M.muzikMu(p("spotify", "Spotify", "Advertisement", 30)));
        verify(!M.muzikMu(p("mpv", "mpv", "film.mkv", 200)));
        verify(!M.muzikMu(p("org.kde.haruna", "Haruna", "ders", 200)));
        verify(M.muzikMu(p("org.kde.elisa", "Elisa", "Track", 200)));
        verify(!M.muzikMu(p("vlc", "VLC", "film.mp4", 200)));
        verify(M.muzikMu(p("vlc", "VLC", "sarki.mp3", 200)));
        verify(M.muzikMu(p("", "Bilinmeyen Calar", "Track", 200)));
    }
    function test_tarayici() {
        verify(!M.muzikMu(p("brave-browser", "Brave", "Video", 300, "https://www.youtube.com/watch?v=abc")));
        verify(!M.muzikMu(p("brave-browser", "Brave", "Short", 40, "https://www.youtube.com/shorts/xyz")));
        verify(M.muzikMu(p("brave-browser", "Brave", "Song", 200, "https://music.youtube.com/watch?v=abc")));
        verify(M.muzikMu(p("firefox", "Mozilla Firefox", "Song", 200, "https://open.spotify.com/track/1")));
        verify(M.muzikMu(p("brave-browser", "Brave", "Mix", 200, "https://artist.bandcamp.com/track/a")));
        verify(!M.muzikMu(p("brave-browser", "Brave", "Dizi", 200, "https://www.netflix.com/watch/1")));
        verify(!M.muzikMu(p("brave-browser", "Brave", "Bilinmeyen adres", 200, "")));
        verify(!M.muzikMu(p("brave-browser", "Brave", "Uzun mix", 1500, "https://music.youtube.com/watch?v=a")));
        compare(M.alanAdi("https://music.youtube.com/watch?v=a"), "music.youtube.com");
    }
    function test_akislar() {
        const o = "Sink Input #1\n\tCorked: no\n\t\tapplication.name = \"vesktop\"\nSink Input #2\n\tCorked: yes\n\t\tapplication.name = \"VLC media player\"\nSink Input #3\n\tCorked: yes\n\t\tapplication.name = \"vesktop\"\n";
        const r = M.akislar(o);
        compare(r.length, 2);
        compare(r[0].ad, "vesktop"); verify(r[0].calan);
        compare(r[1].ad, "VLC media player"); verify(!r[1].calan);
        compare(M.akislar("").length, 0);
    }
}
