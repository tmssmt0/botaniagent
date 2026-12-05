import QtQuick

// Konusma balonunun maskota bakan basamakli ucu; balonun sag kenarina konur
Item {
    width: 14
    height: 16
    Rectangle { width: 8; height: 16; color: Tema.ink }
    Rectangle { y: 2; width: 6; height: 12; color: Tema.cream }
    Rectangle { x: 8; y: 4; width: 6; height: 8; color: Tema.ink }
    Rectangle { x: 6; y: 6; width: 6; height: 4; color: Tema.cream }
}
