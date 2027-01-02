// Reports of "Test PNC Cells". Every layout names its own file. The switch lets a report set a filter or a language itself.

report 62744 "PNC Base"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Lay;
    dataset { dataitem(Row; "PNC Row") { column(N; "No.") { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'Pnc62744.rdlc'; } }

    trigger OnInitReport()
    var
        Sw: Codeunit "PNC Switch";
    begin
        case Sw.Mode() of
            'range':
                Row.SetRange("No.", 2, 3);
        end;
    end;
}

report 62745 "PNC Div Filter"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Lay;
    dataset { dataitem(Row; "PNC Row") { DataItemTableView = where("No." = filter(2 ..)); column(N; "No.") { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'Pnc62745.rdlc'; } }
}

report 62746 "PNC Div Sort"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Lay;
    dataset { dataitem(Row; "PNC Row") { DataItemTableView = sorting(Txt); column(N; "No.") { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'Pnc62746.rdlc'; } }
}

report 62747 "PNC Div Both"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Lay;
    dataset { dataitem(Row; "PNC Row") { DataItemTableView = sorting(Txt) where("No." = filter(2 ..)); column(N; "No.") { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'Pnc62747.rdlc'; } }
}

report 62748 "PNC Two Items"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Lay;
    dataset
    {
        dataitem(Row; "PNC Row") { column(N; "No.") { } }
        dataitem(Again; "PNC Row") { }
    }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'Pnc62748.rdlc'; } }
}

report 62749 "PNC Extended"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Lay;
    dataset { dataitem(Row; "PNC Row") { column(N; "No.") { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'Pnc62749.rdlc'; } }
}

reportextension 62744 "PNC Extension" extends "PNC Extended"
{
    dataset { add(Row) { column(Extra; Txt) { } } }
}

report 62750 "PNC NoCap"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Lay;
    dataset { dataitem(Row; "PNC Row") { column(N; "No.") { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'Pnc62750.rdlc'; } }

    trigger OnInitReport()
    var
        Sw: Codeunit "PNC Switch";
    begin
        case Sw.Mode() of
            'glob':
                GlobalLanguage(1031);
            'curr':
                CurrReport.Language := 1031;
        end;
    end;
}

report 62751 "PNC Cap"
{
    Caption = 'PNC Cap Text';
    UseRequestPage = false;
    DefaultRenderingLayout = Lay;
    dataset { dataitem(Row; "PNC Row") { column(N; "No.") { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'Pnc62751.rdlc'; } }

    trigger OnInitReport()
    var
        Sw: Codeunit "PNC Switch";
    begin
        case Sw.Mode() of
            'glob':
                GlobalLanguage(1031);
            'curr':
                CurrReport.Language := 1031;
        end;
    end;
}

report 62752 "PNC ML Enu"
{
    CaptionML = ENU = 'PNC Enu only';
    UseRequestPage = false;
    DefaultRenderingLayout = Lay;
    dataset { dataitem(Row; "PNC Row") { column(N; "No.") { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'Pnc62752.rdlc'; } }

    trigger OnInitReport()
    var
        Sw: Codeunit "PNC Switch";
    begin
        case Sw.Mode() of
            'glob':
                GlobalLanguage(1031);
            'curr':
                CurrReport.Language := 1031;
        end;
    end;
}

report 62753 "PNC ML Two"
{
    CaptionML = ENU = 'PNC Enu two', DEU = 'PNC Deu two';
    UseRequestPage = false;
    DefaultRenderingLayout = Lay;
    dataset { dataitem(Row; "PNC Row") { column(N; "No.") { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'Pnc62753.rdlc'; } }

    trigger OnInitReport()
    var
        Sw: Codeunit "PNC Switch";
    begin
        case Sw.Mode() of
            'glob':
                GlobalLanguage(1031);
            'curr':
                CurrReport.Language := 1031;
        end;
    end;
}

report 62754 "PNC Len 1"
{
    Caption = 'Q';
    UseRequestPage = false;
    DefaultRenderingLayout = Lay;
    dataset { dataitem(Row; "PNC Row") { column(N; "No.") { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'Pnc62754.rdlc'; } }
}

report 62755 "PNC Len 100"
{
    Caption = 'A123456789B123456789C123456789D123456789E123456789F123456789G123456789H123456789I123456789J123456789';
    UseRequestPage = false;
    DefaultRenderingLayout = Lay;
    dataset { dataitem(Row; "PNC Row") { column(N; "No.") { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'Pnc62755.rdlc'; } }
}

report 62756 "PNC Len 249"
{
    Caption = 'A123456789B123456789C123456789D123456789E123456789F123456789G123456789H123456789I123456789J123456789K123456789L123456789M123456789N123456789O123456789P123456789Q123456789R123456789S123456789T123456789U123456789V123456789W123456789X123456789Y12345678';
    UseRequestPage = false;
    DefaultRenderingLayout = Lay;
    dataset { dataitem(Row; "PNC Row") { column(N; "No.") { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'Pnc62756.rdlc'; } }
}

report 62757 "PNC Len 250"
{
    Caption = 'A123456789B123456789C123456789D123456789E123456789F123456789G123456789H123456789I123456789J123456789K123456789L123456789M123456789N123456789O123456789P123456789Q123456789R123456789S123456789T123456789U123456789V123456789W123456789X123456789Y123456789';
    UseRequestPage = false;
    DefaultRenderingLayout = Lay;
    dataset { dataitem(Row; "PNC Row") { column(N; "No.") { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'Pnc62757.rdlc'; } }
}

report 62758 "PNC Len 251"
{
    Caption = 'A123456789B123456789C123456789D123456789E123456789F123456789G123456789H123456789I123456789J123456789K123456789L123456789M123456789N123456789O123456789P123456789Q123456789R123456789S123456789T123456789U123456789V123456789W123456789X123456789Y123456789Z';
    UseRequestPage = false;
    DefaultRenderingLayout = Lay;
    dataset { dataitem(Row; "PNC Row") { column(N; "No.") { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'Pnc62758.rdlc'; } }
}

report 62759 "PNC Len 260"
{
    Caption = 'A123456789B123456789C123456789D123456789E123456789F123456789G123456789H123456789I123456789J123456789K123456789L123456789M123456789N123456789O123456789P123456789Q123456789R123456789S123456789T123456789U123456789V123456789W123456789X123456789Y123456789Z123456789';
    UseRequestPage = false;
    DefaultRenderingLayout = Lay;
    dataset { dataitem(Row; "PNC Row") { column(N; "No.") { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'Pnc62759.rdlc'; } }
}

report 62760 "PNC Len 300"
{
    Caption = 'A123456789B123456789C123456789D123456789E123456789F123456789G123456789H123456789I123456789J123456789K123456789L123456789M123456789N123456789O123456789P123456789Q123456789R123456789S123456789T123456789U123456789V123456789W123456789X123456789Y123456789Z123456789a123456789b123456789c123456789d123456789';
    UseRequestPage = false;
    DefaultRenderingLayout = Lay;
    dataset { dataitem(Row; "PNC Row") { column(N; "No.") { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'Pnc62760.rdlc'; } }
}

// The one dot of this caption is its character 281.
report 62761 "PNC Len 300 Dot"
{
    Caption = 'A123456789B123456789C123456789D123456789E123456789F123456789G123456789H123456789I123456789J123456789K123456789L123456789M123456789N123456789O123456789P123456789Q123456789R123456789S123456789T123456789U123456789V123456789W123456789X123456789Y123456789Z123456789a123456789b123456789.123456789d123456789';
    UseRequestPage = false;
    DefaultRenderingLayout = Lay;
    dataset { dataitem(Row; "PNC Row") { column(N; "No.") { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'Pnc62761.rdlc'; } }
}

report 62762 "PNC ML Long"
{
    CaptionML = ENU = 'A123456789B123456789C123456789D123456789E123456789F123456789G123456789H123456789I123456789J123456789K123456789L123456789M123456789N123456789O123456789P123456789Q123456789R123456789S123456789T123456789U123456789V123456789W123456789X123456789Y123456789Z123456789a123456789b123456789c123456789d123456789', DEU = 'PNC kurz';
    UseRequestPage = false;
    DefaultRenderingLayout = Lay;
    dataset { dataitem(Row; "PNC Row") { column(N; "No.") { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'Pnc62762.rdlc'; } }
}
