// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own tables 97722 to 97724 and the pages in this file
// Tables and pages of the CaptionClass run count tests
// local object: the number of expression fields and of page controls is what the tests check.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// BC versions: 27.0+

table 97722 "LT CapPg Cnt 1"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(10; A; Code[20]) { CaptionClass = ClsA(); }
        field(21; P1; Code[20]) { }
        field(22; P2; Code[20]) { }
        field(23; P3; Code[20]) { }
        field(24; P4; Code[20]) { }
        field(25; P5; Code[20]) { }
        field(26; P6; Code[20]) { }
        field(27; P7; Code[20]) { }
        field(28; P8; Code[20]) { }
    }

    local procedure ClsA(): Text
    var
        Log: Codeunit "LT CapPg Log";
    begin
        Log.Run('A', "No.");
        exit('3,A text');
    end;
}

table 97723 "LT CapPg Cnt 2"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(10; A; Code[20]) { CaptionClass = ClsA(); }
        field(11; B; Code[20]) { CaptionClass = ClsB(); }
        field(21; P1; Code[20]) { }
        field(22; P2; Code[20]) { }
        field(23; P3; Code[20]) { }
        field(24; P4; Code[20]) { }
        field(25; P5; Code[20]) { }
        field(26; P6; Code[20]) { }
        field(27; P7; Code[20]) { }
        field(28; P8; Code[20]) { }
    }

    local procedure ClsA(): Text
    var
        Log: Codeunit "LT CapPg Log";
    begin
        Log.Run('A', "No.");
        exit('3,A text');
    end;

    local procedure ClsB(): Text
    var
        Log: Codeunit "LT CapPg Log";
    begin
        Log.Run('B', "No.");
        exit('3,B text');
    end;
}

table 97724 "LT CapPg Cnt 3"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(10; A; Code[20]) { CaptionClass = ClsA(); }
        field(11; B; Code[20]) { CaptionClass = ClsB(); }
        field(12; D; Code[20]) { CaptionClass = ClsD(); }
        field(21; P1; Code[20]) { }
        field(22; P2; Code[20]) { }
        field(23; P3; Code[20]) { }
        field(24; P4; Code[20]) { }
        field(25; P5; Code[20]) { }
        field(26; P6; Code[20]) { }
        field(27; P7; Code[20]) { }
        field(28; P8; Code[20]) { }
    }

    local procedure ClsA(): Text
    var
        Log: Codeunit "LT CapPg Log";
    begin
        Log.Run('A', "No.");
        exit('3,A text');
    end;

    local procedure ClsB(): Text
    var
        Log: Codeunit "LT CapPg Log";
    begin
        Log.Run('B', "No.");
        exit('3,B text');
    end;

    local procedure ClsD(): Text
    var
        Log: Codeunit "LT CapPg Log";
    begin
        Log.Run('D', "No.");
        exit('3,D text');
    end;
}

page 97732 "LT CapPg C1"
{
    PageType = Card;
    SourceTable = "LT CapPg Cnt 2";
    Caption = 'CapPg C1';

    layout
    {
        area(Content)
        {
            field(A; Rec.A) { ApplicationArea = All; }
        }
    }
}

page 97733 "LT CapPg C3"
{
    PageType = Card;
    SourceTable = "LT CapPg Cnt 2";
    Caption = 'CapPg C3';

    layout
    {
        area(Content)
        {
            field(A; Rec.A) { ApplicationArea = All; }
            field(B; Rec.B) { ApplicationArea = All; }
            field(P1; Rec.P1) { ApplicationArea = All; }
        }
    }
}

page 97805 "LT CapPg C8"
{
    PageType = Card;
    SourceTable = "LT CapPg Cnt 2";
    Caption = 'CapPg C8';

    layout
    {
        area(Content)
        {
            field(A; Rec.A) { ApplicationArea = All; }
            field(B; Rec.B) { ApplicationArea = All; }
            field(P1; Rec.P1) { ApplicationArea = All; }
            field(P2; Rec.P2) { ApplicationArea = All; }
            field(P3; Rec.P3) { ApplicationArea = All; }
            field(P4; Rec.P4) { ApplicationArea = All; }
            field(P5; Rec.P5) { ApplicationArea = All; }
            field(P6; Rec.P6) { ApplicationArea = All; }
        }
    }
}

page 97806 "LT CapPg C0"
{
    PageType = Card;
    SourceTable = "LT CapPg Cnt 2";
    Caption = 'CapPg C0';

    layout
    {
        area(Content)
        {
        }
    }
}

page 97807 "LT CapPg C3None"
{
    PageType = Card;
    SourceTable = "LT CapPg Cnt 2";
    Caption = 'CapPg C3None';

    layout
    {
        area(Content)
        {
            field(P1; Rec.P1) { ApplicationArea = All; }
            field(P2; Rec.P2) { ApplicationArea = All; }
            field(P3; Rec.P3) { ApplicationArea = All; }
        }
    }
}

page 97808 "LT CapPg C1Act"
{
    PageType = Card;
    SourceTable = "LT CapPg Cnt 2";
    Caption = 'CapPg C1Act';

    layout
    {
        area(Content)
        {
            field(A; Rec.A) { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act) { ApplicationArea = All; trigger OnAction() begin end; }
        }
    }
}

page 97738 "LT CapPg C3Act"
{
    PageType = Card;
    SourceTable = "LT CapPg Cnt 2";
    Caption = 'CapPg C3Act';

    layout
    {
        area(Content)
        {
            field(A; Rec.A) { ApplicationArea = All; }
            field(B; Rec.B) { ApplicationArea = All; }
            field(P1; Rec.P1) { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act) { ApplicationArea = All; trigger OnAction() begin end; }
        }
    }
}

page 97809 "LT CapPg C8Act"
{
    PageType = Card;
    SourceTable = "LT CapPg Cnt 2";
    Caption = 'CapPg C8Act';

    layout
    {
        area(Content)
        {
            field(A; Rec.A) { ApplicationArea = All; }
            field(B; Rec.B) { ApplicationArea = All; }
            field(P1; Rec.P1) { ApplicationArea = All; }
            field(P2; Rec.P2) { ApplicationArea = All; }
            field(P3; Rec.P3) { ApplicationArea = All; }
            field(P4; Rec.P4) { ApplicationArea = All; }
            field(P5; Rec.P5) { ApplicationArea = All; }
            field(P6; Rec.P6) { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act) { ApplicationArea = All; trigger OnAction() begin end; }
        }
    }
}

page 97810 "LT CapPg C3Grp"
{
    PageType = Card;
    SourceTable = "LT CapPg Cnt 2";
    Caption = 'CapPg C3Grp';

    layout
    {
        area(Content)
        {
            group(G1)
            {
            field(A; Rec.A) { ApplicationArea = All; }
            group(G2)
            {
            field(B; Rec.B) { ApplicationArea = All; }
            field(P1; Rec.P1) { ApplicationArea = All; }
            }
            }
        }
    }
}

page 97811 "LT CapPg C3Var"
{
    PageType = Card;
    SourceTable = "LT CapPg Cnt 2";
    Caption = 'CapPg C3Var';

    layout
    {
        area(Content)
        {
            field(A; Rec.A) { ApplicationArea = All; }
            field(B; Rec.B) { ApplicationArea = All; }
            field(V; Vr) { ApplicationArea = All; }
        }
    }
    var
        Vr: Text;
}

page 97812 "LT CapPg C3Hid"
{
    PageType = Card;
    SourceTable = "LT CapPg Cnt 2";
    Caption = 'CapPg C3Hid';

    layout
    {
        area(Content)
        {
            field(A; Rec.A) { ApplicationArea = All; }
            field(B; Rec.B) { ApplicationArea = All; }
            field(P1; Rec.P1) { ApplicationArea = All; Visible = false; }
        }
    }
}

page 97743 "LT CapPg C3Lines"
{
    PageType = Card;
    SourceTable = "LT CapPg Cnt 2";
    Caption = 'CapPg C3Lines';

    layout
    {
        area(Content)
        {
            field(A; Rec.A) { ApplicationArea = All; }
            field(B; Rec.B) { ApplicationArea = All; }
            field(P1; Rec.P1) { ApplicationArea = All; }
            part(Lines; "LT CapPg ListPart") { ApplicationArea = All; }
        }
    }
}

page 97744 "LT CapPg C3x3"
{
    PageType = Card;
    SourceTable = "LT CapPg Cnt 3";
    Caption = 'CapPg C3x3';

    layout
    {
        area(Content)
        {
            field(A; Rec.A) { ApplicationArea = All; }
            field(B; Rec.B) { ApplicationArea = All; }
            field(D; Rec.D) { ApplicationArea = All; }
        }
    }
}

page 97745 "LT CapPg C8x3"
{
    PageType = Card;
    SourceTable = "LT CapPg Cnt 3";
    Caption = 'CapPg C8x3';

    layout
    {
        area(Content)
        {
            field(A; Rec.A) { ApplicationArea = All; }
            field(B; Rec.B) { ApplicationArea = All; }
            field(D; Rec.D) { ApplicationArea = All; }
            field(P1; Rec.P1) { ApplicationArea = All; }
            field(P2; Rec.P2) { ApplicationArea = All; }
            field(P3; Rec.P3) { ApplicationArea = All; }
            field(P4; Rec.P4) { ApplicationArea = All; }
            field(P5; Rec.P5) { ApplicationArea = All; }
        }
    }
}

page 97813 "LT CapPg C1x1"
{
    PageType = Card;
    SourceTable = "LT CapPg Cnt 1";
    Caption = 'CapPg C1x1';

    layout
    {
        area(Content)
        {
            field(A; Rec.A) { ApplicationArea = All; }
        }
    }
}

page 97747 "LT CapPg C3x1"
{
    PageType = Card;
    SourceTable = "LT CapPg Cnt 1";
    Caption = 'CapPg C3x1';

    layout
    {
        area(Content)
        {
            field(A; Rec.A) { ApplicationArea = All; }
            field(P1; Rec.P1) { ApplicationArea = All; }
            field(P2; Rec.P2) { ApplicationArea = All; }
        }
    }
}

page 97748 "LT CapPg C8x1"
{
    PageType = Card;
    SourceTable = "LT CapPg Cnt 1";
    Caption = 'CapPg C8x1';

    layout
    {
        area(Content)
        {
            field(A; Rec.A) { ApplicationArea = All; }
            field(P1; Rec.P1) { ApplicationArea = All; }
            field(P2; Rec.P2) { ApplicationArea = All; }
            field(P3; Rec.P3) { ApplicationArea = All; }
            field(P4; Rec.P4) { ApplicationArea = All; }
            field(P5; Rec.P5) { ApplicationArea = All; }
            field(P6; Rec.P6) { ApplicationArea = All; }
            field(P7; Rec.P7) { ApplicationArea = All; }
        }
    }
}

page 97814 "LT CapPg L1"
{
    PageType = List;
    SourceTable = "LT CapPg Cnt 2";
    Caption = 'CapPg L1';

    layout
    {
        area(Content)
        {
            repeater(G)
            {
            field(A; Rec.A) { ApplicationArea = All; }
            }
        }
    }
}

page 97750 "LT CapPg L3"
{
    PageType = List;
    SourceTable = "LT CapPg Cnt 2";
    Caption = 'CapPg L3';

    layout
    {
        area(Content)
        {
            repeater(G)
            {
            field(A; Rec.A) { ApplicationArea = All; }
            field(B; Rec.B) { ApplicationArea = All; }
            field(P1; Rec.P1) { ApplicationArea = All; }
            }
        }
    }
}

page 97751 "LT CapPg L8"
{
    PageType = List;
    SourceTable = "LT CapPg Cnt 2";
    Caption = 'CapPg L8';

    layout
    {
        area(Content)
        {
            repeater(G)
            {
            field(A; Rec.A) { ApplicationArea = All; }
            field(B; Rec.B) { ApplicationArea = All; }
            field(P1; Rec.P1) { ApplicationArea = All; }
            field(P2; Rec.P2) { ApplicationArea = All; }
            field(P3; Rec.P3) { ApplicationArea = All; }
            field(P4; Rec.P4) { ApplicationArea = All; }
            field(P5; Rec.P5) { ApplicationArea = All; }
            field(P6; Rec.P6) { ApplicationArea = All; }
            }
        }
    }
}
