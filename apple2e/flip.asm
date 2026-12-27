    LDA @{global.page}
    BEQ show_page_one
    BIT @{global.raw.Page2}
    JMP flip_complete
show_page_one:
    BIT @{global.raw.Page1}
flip_complete:
    EOR #1
    STA @{global.page}
    RTS
