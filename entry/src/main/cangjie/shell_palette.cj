package ohos_app_cangjie_entry

class ShellPalette {
    let page: UInt32
    let card: UInt32
    let text: UInt32
    let muted: UInt32
    let separator: UInt32

    init(page!: UInt32, card!: UInt32, text!: UInt32, muted!: UInt32, separator!: UInt32) {
        this.page = page
        this.card = card
        this.text = text
        this.muted = muted
        this.separator = separator
    }
}

let lightPalette = ShellPalette(
    page: 0xFFFFFF,
    card: 0xF0F0F6,
    text: 0x151518,
    muted: 0x656570,
    separator: 0xD7D7DF
)
let darkPalette = ShellPalette(
    page: 0x151518,
    card: 0x28282D,
    text: 0xF4F4F8,
    muted: 0xB1B1BB,
    separator: 0x41414A
)
let accent: UInt32 = 0x0069D9
