// Issue 6924 (al-runtime-rs): a modal page with two page extensions that hold close triggers, one in the app of the page
// (XApp A) and one in the main test app, closed after its handler raised an error. The extension of the other app.
pageextension 55406 "MX PA Y" extends "MX PA"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Hit('A.qy', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('A.cy', '');
    end;

    var
        Cfg: Codeunit "MX Cfg";
}

pageextension 55407 "MX PB Y" extends "MX PB"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Hit('B.qy', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('B.cy', '');
    end;

    var
        Cfg: Codeunit "MX Cfg";
}

pageextension 55408 "MX PC Y" extends "MX PC"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Hit('C.qy', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('C.cy', '');
    end;

    var
        Cfg: Codeunit "MX Cfg";
}

pageextension 55409 "MX C0 Y" extends "MX C0"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Hit('H.qy', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('H.cy', '');
    end;

    var
        Cfg: Codeunit "MX Cfg";
}

pageextension 55410 "MX C2 Y" extends "MX C2"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Hit('H.qy', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('H.cy', '');
    end;

    var
        Cfg: Codeunit "MX Cfg";
}

pageextension 55411 "MX L0 Y" extends "MX L0"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Hit('H.qy', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('H.cy', '');
    end;

    var
        Cfg: Codeunit "MX Cfg";
}

