// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-onqueryclosepage-trigger
// Scope: in-scope
// Fixtures used: codeunit "MX Cfg" and the pages of tests/al-language-xapp-a/MxModalCloseTwoExt.al
// local object: a page extension in another app than the page is the subject; no shared fixture has one with traced close triggers.
// BC versions: 27, 28, 29
// Probe: al-runner issue 6924. The page extensions of the other app. The cells and the key of the trace are in MxModalCloseTwoExtTests.al.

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

