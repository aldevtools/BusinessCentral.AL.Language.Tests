// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-designing-parts
// Scope: in-scope. A host field's OnValidate writes the rows a ListPart shows: a host with a hidden second part (over the same table or another one),
//   a Document with one part, and two parts linked by a field outside the host's key, with and without a validate that changes that field.
// Fixtures used: Probe Observer (codeunit 69160); SH Trace (codeunit 53001)
// Probe: al-runner issues 11038 and 11049. Measured on a local BC 28.5. Cell name: <host>_<HS hidden part over the same table | HT over another table |
//   HH hidden part that is the same page as the visible one (both log as part 1) |
//   One | NK two parts, non-key link | NKT non-key link, second part over another table>_<operation of the host field>.
//   Trace: o<n> OnOpenPage, r<n> OnAfterGetRecord, c<n> OnAfterGetCurrRecord of part n.
// BC versions: 27, 28, 29 by CI
table 86044 "LT PRH Head"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Link No."; Code[20]) { }
        field(3; Op; Code[20])
        {
            trigger OnValidate()
            var
                Line: Record "LT PRH Line";
            begin
                case Op of
                    'MODALL':
                        begin
                            Line.SetRange("Head No.", "No.");
                            Line.ModifyAll("Group Code", 'NEW');
                        end;
                    'INS':
                        begin
                            Line."Head No." := "No.";
                            Line.Book := 'H';
                            Line."Group Code" := 'NEW';
                            Line.Qty := 9;
                            Line.Insert();
                        end;
                    'MOD':
                        begin
                            Line.Get("No.", 'D');
                            Line."Group Code" := 'NEW';
                            Line.Modify();
                        end;
                    'DEL':
                        begin
                            Line.Get("No.", 'B');
                            Line.Delete();
                        end;
                    'LALL':
                        begin
                            Line.SetRange("Head No.", "Link No.");
                            Line.ModifyAll("Group Code", 'NEW');
                        end;
                    'MOVENEW':
                        begin
                            "Link No." := 'L2';
                            Line.SetRange("Head No.", 'L2');
                            Line.ModifyAll("Group Code", 'NEW');
                        end;
                    'MOVEOLD':
                        begin
                            "Link No." := 'L2';
                            Line.SetRange("Head No.", 'L1');
                            Line.ModifyAll("Group Code", 'NEW');
                        end;
                    'MOVE':
                        "Link No." := 'L2';
                    'KEYNEW':
                        begin
                            "No." := 'H9';
                            Line.SetRange("Head No.", 'H9');
                            Line.ModifyAll("Group Code", 'NEW');
                        end;
                    'KEYOLD':
                        begin
                            "No." := 'H9';
                            Line.SetRange("Head No.", 'H2');
                            Line.ModifyAll("Group Code", 'NEW');
                        end;
                end;
            end;
        }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 86045 "LT PRH Line"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Head No."; Code[20]) { }
        field(2; Book; Code[10]) { }
        field(3; "Group Code"; Code[20]) { }
        field(4; Qty; Integer) { }
    }
    keys { key(PK; "Head No.", Book) { Clustered = true; } }
}

table 86046 "LT PRH Line B"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Head No."; Code[20]) { }
        field(2; Book; Code[10]) { }
        field(3; "Group Code"; Code[20]) { }
        field(4; Qty; Integer) { }
    }
    keys { key(PK; "Head No.", Book) { Clustered = true; } }
}

page 86047 "LT PRH P1"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Line";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Book; Rec.Book) { }
                field("Group Code"; Rec."Group Code") { }
                field(Qty; Rec.Qty) { }
            }
        }
    }
    trigger OnOpenPage()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('o1');
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('r1 ' + Rec.Book);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('c1 ' + Rec.Book);
    end;
}

page 86048 "LT PRH P2"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Line";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Book; Rec.Book) { }
                field("Group Code"; Rec."Group Code") { }
                field(Qty; Rec.Qty) { }
            }
        }
    }
    trigger OnOpenPage()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('o2');
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('r2 ' + Rec.Book);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('c2 ' + Rec.Book);
    end;
}

page 86049 "LT PRH P2B"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Line B";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Book; Rec.Book) { }
                field("Group Code"; Rec."Group Code") { }
                field(Qty; Rec.Qty) { }
            }
        }
    }
    trigger OnOpenPage()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('o2');
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('r2 ' + Rec.Book);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('c2 ' + Rec.Book);
    end;
}

page 86050 "LT PRH Card HS"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Op; Rec.Op) { }
            }
            part(P1; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRH P2")
            {
                SubPageLink = "Head No." = field("No.");
                Visible = Multi;
            }
        }
    }
    var
        Multi: Boolean;
}

page 86051 "LT PRH Card HT"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Op; Rec.Op) { }
            }
            part(P1; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRH P2B")
            {
                SubPageLink = "Head No." = field("No.");
                Visible = Multi;
            }
        }
    }
    var
        Multi: Boolean;
}

page 86052 "LT PRH LP HS"
{
    PageType = ListPlus;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Op; Rec.Op) { }
            }
            part(P1; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRH P2")
            {
                SubPageLink = "Head No." = field("No.");
                Visible = Multi;
            }
        }
    }
    var
        Multi: Boolean;
}

page 86053 "LT PRH LP HT"
{
    PageType = ListPlus;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Op; Rec.Op) { }
            }
            part(P1; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRH P2B")
            {
                SubPageLink = "Head No." = field("No.");
                Visible = Multi;
            }
        }
    }
    var
        Multi: Boolean;
}

page 86054 "LT PRH WS HS"
{
    PageType = Worksheet;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Op; Rec.Op) { }
            }
            part(P1; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRH P2")
            {
                SubPageLink = "Head No." = field("No.");
                Visible = Multi;
            }
        }
    }
    var
        Multi: Boolean;
}

page 86055 "LT PRH WS HT"
{
    PageType = Worksheet;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Op; Rec.Op) { }
            }
            part(P1; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRH P2B")
            {
                SubPageLink = "Head No." = field("No.");
                Visible = Multi;
            }
        }
    }
    var
        Multi: Boolean;
}

page 86056 "LT PRH Doc HS"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Op; Rec.Op) { }
            }
            part(P1; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRH P2")
            {
                SubPageLink = "Head No." = field("No.");
                Visible = Multi;
            }
        }
    }
    var
        Multi: Boolean;
}

page 86057 "LT PRH Doc HT"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Op; Rec.Op) { }
            }
            part(P1; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRH P2B")
            {
                SubPageLink = "Head No." = field("No.");
                Visible = Multi;
            }
        }
    }
    var
        Multi: Boolean;
}

page 86058 "LT PRH Doc One"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Op; Rec.Op) { }
            }
            part(P1; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

page 86059 "LT PRH Card NK"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Op; Rec.Op) { }
            }
            part(P1; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("Link No.");
            }
            part(P2; "LT PRH P2")
            {
                SubPageLink = "Head No." = field("Link No.");

            }
        }
    }
}

page 86060 "LT PRH LP NK"
{
    PageType = ListPlus;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Op; Rec.Op) { }
            }
            part(P1; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("Link No.");
            }
            part(P2; "LT PRH P2")
            {
                SubPageLink = "Head No." = field("Link No.");

            }
        }
    }
}

page 86061 "LT PRH WS NK"
{
    PageType = Worksheet;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Op; Rec.Op) { }
            }
            part(P1; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("Link No.");
            }
            part(P2; "LT PRH P2")
            {
                SubPageLink = "Head No." = field("Link No.");

            }
        }
    }
}

page 86062 "LT PRH Doc NK"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Op; Rec.Op) { }
            }
            part(P1; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("Link No.");
            }
            part(P2; "LT PRH P2")
            {
                SubPageLink = "Head No." = field("Link No.");

            }
        }
    }
}

page 86063 "LT PRH Card NKT"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Op; Rec.Op) { }
            }
            part(P1; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("Link No.");
            }
            part(P2; "LT PRH P2B")
            {
                SubPageLink = "Head No." = field("Link No.");

            }
        }
    }
}

page 86073 "LT PRH LP NKT"
{
    PageType = ListPlus;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Op; Rec.Op) { }
            }
            part(P1; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("Link No.");
            }
            part(P2; "LT PRH P2B")
            {
                SubPageLink = "Head No." = field("Link No.");

            }
        }
    }
}

page 86074 "LT PRH WS NKT"
{
    PageType = Worksheet;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Op; Rec.Op) { }
            }
            part(P1; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("Link No.");
            }
            part(P2; "LT PRH P2B")
            {
                SubPageLink = "Head No." = field("Link No.");

            }
        }
    }
}

page 86075 "LT PRH Doc NKT"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Op; Rec.Op) { }
            }
            part(P1; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("Link No.");
            }
            part(P2; "LT PRH P2B")
            {
                SubPageLink = "Head No." = field("Link No.");

            }
        }
    }
}

page 86105 "LT PRH Card HH"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Op; Rec.Op) { }
            }
            part(P1; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("No.");
                Visible = Multi;
            }
        }
    }
    var
        Multi: Boolean;
}

page 86106 "LT PRH LP HH"
{
    PageType = ListPlus;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Op; Rec.Op) { }
            }
            part(P1; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("No.");
                Visible = Multi;
            }
        }
    }
    var
        Multi: Boolean;
}

page 86107 "LT PRH WS HH"
{
    PageType = Worksheet;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Op; Rec.Op) { }
            }
            part(P1; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("No.");
                Visible = Multi;
            }
        }
    }
    var
        Multi: Boolean;
}

page 86108 "LT PRH Doc HH"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRH Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Op; Rec.Op) { }
            }
            part(P1; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRH P1")
            {
                SubPageLink = "Head No." = field("No.");
                Visible = Multi;
            }
        }
    }
    var
        Multi: Boolean;
}

codeunit 86064 "LT PRH Hidden Card"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Head: Record "LT PRH Head";
        Line: Record "LT PRH Line";
        LineB: Record "LT PRH Line B";
        No: Code[20];
        Qty: Integer;
    begin
        LineB.DeleteAll();
        Line.DeleteAll();
        Head.DeleteAll();
        AddHead('H1', 'H1');
        AddHead('H2', 'L1');
        AddHead('H9', 'H9');
        foreach No in Numbers() do begin
            Line."Head No." := No;
            LineB."Head No." := No;
            Line."Group Code" := 'OLD';
            LineB."Group Code" := 'TWO';
            Qty += 10;
            Line.Book := 'B';
            Line.Qty := Qty;
            Line.Insert();
            Line.Book := 'D';
            Line.Qty := Qty + 1;
            Line.Insert();
            LineB.Book := 'B';
            LineB.Qty := Qty + 2;
            LineB.Insert();
            LineB.Book := 'D';
            LineB.Qty := Qty + 3;
            LineB.Insert();
            if true then begin
                Line.Book := 'F';
                Line.Qty := Qty + 4;
                Line.Insert();
                LineB.Book := 'F';
                LineB.Qty := Qty + 5;
                LineB.Insert();
            end;
        end;
        Commit();
        Log.Reset();
    end;

    local procedure Numbers() Result: List of [Code[20]]
    begin
        Result.Add('H2');
        Result.Add('H9');
        Result.Add('L1');
        Result.Add('L2');
    end;

    local procedure AddHead(No: Code[20]; LinkNo: Code[20])
    var
        Head: Record "LT PRH Head";
    begin
        Head."No." := No;
        Head."Link No." := LinkNo;
        Head.Insert();
    end;

    local procedure Stored() Result: Text
    var
        Head: Record "LT PRH Head";
        Line: Record "LT PRH Line";
    begin
        if Head.FindSet() then
            repeat
                Result += Head."No." + '>' + Head."Link No." + ';';
            until Head.Next() = 0;
        Result += '|';
        if Line.FindSet() then
            repeat
                if Line."Group Code" <> 'OLD' then
                    Result += Line."Head No." + '/' + Line.Book + '/' + Line."Group Code" + ';';
            until Line.Next() = 0;
        Result += '|' + Format(Line.Count());
    end;

    [Test]
    procedure Card_HS_MODALL()
    var
        Host: TestPage "LT PRH Card HS";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MODALL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Card_HS_MODALL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Card_HS_MODALL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/NEW/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/10;D/NEW/11;F/NEW/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/B/NEW;H2/D/NEW;H2/F/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_Card_HS_MODALL(var Host: TestPage "LT PRH Card HS"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Card_HS_MODALL(var Host: TestPage "LT PRH Card HS") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Card_HS_MODALL(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Card_HS_INS()
    var
        Host: TestPage "LT PRH Card HS";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('INS');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Card_HS_INS(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Card_HS_INS(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 H;r1 H;c1 H;r2 H;r2 H;c2 H;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/OLD/11;F/OLD/14;H/NEW/9;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;r1 H;r1 H;c1 H;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/H/NEW;|13');
        Observer.Verify();
    end;

    local procedure Txt1_Card_HS_INS(var Host: TestPage "LT PRH Card HS"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Card_HS_INS(var Host: TestPage "LT PRH Card HS") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Card_HS_INS(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Card_HS_MOD()
    var
        Host: TestPage "LT PRH Card HS";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOD');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Card_HS_MOD(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Card_HS_MOD(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;r2 D;r2 D;c2 D;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/NEW/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/D/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_Card_HS_MOD(var Host: TestPage "LT PRH Card HS"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Card_HS_MOD(var Host: TestPage "LT PRH Card HS") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Card_HS_MOD(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Card_HS_DEL()
    var
        Host: TestPage "LT PRH Card HS";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('DEL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Card_HS_DEL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Card_HS_DEL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;r2 D;r2 D;c2 D;');
        Observer.Expect('p1', 'D/OLD/11');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'D/OLD/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;||11');
        Observer.Verify();
    end;

    local procedure Txt1_Card_HS_DEL(var Host: TestPage "LT PRH Card HS"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Card_HS_DEL(var Host: TestPage "LT PRH Card HS") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Card_HS_DEL(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Card_HT_MODALL()
    var
        Host: TestPage "LT PRH Card HT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MODALL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Card_HT_MODALL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Card_HT_MODALL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('p1', 'B/NEW/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/10;D/NEW/11;F/NEW/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/B/NEW;H2/D/NEW;H2/F/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_Card_HT_MODALL(var Host: TestPage "LT PRH Card HT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Card_HT_MODALL(var Host: TestPage "LT PRH Card HT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Card_HT_MODALL(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Card_HT_INS()
    var
        Host: TestPage "LT PRH Card HT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('INS');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Card_HT_INS(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Card_HT_INS(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 H;r1 H;c1 H;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/OLD/11;F/OLD/14;H/NEW/9;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;r1 H;r1 H;c1 H;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/H/NEW;|13');
        Observer.Verify();
    end;

    local procedure Txt1_Card_HT_INS(var Host: TestPage "LT PRH Card HT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Card_HT_INS(var Host: TestPage "LT PRH Card HT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Card_HT_INS(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Card_HT_MOD()
    var
        Host: TestPage "LT PRH Card HT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOD');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Card_HT_MOD(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Card_HT_MOD(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/NEW/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/D/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_Card_HT_MOD(var Host: TestPage "LT PRH Card HT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Card_HT_MOD(var Host: TestPage "LT PRH Card HT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Card_HT_MOD(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Card_HT_DEL()
    var
        Host: TestPage "LT PRH Card HT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('DEL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Card_HT_DEL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Card_HT_DEL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;');
        Observer.Expect('p1', 'D/OLD/11');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'D/OLD/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;||11');
        Observer.Verify();
    end;

    local procedure Txt1_Card_HT_DEL(var Host: TestPage "LT PRH Card HT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Card_HT_DEL(var Host: TestPage "LT PRH Card HT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Card_HT_DEL(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Card_HH_MODALL()
    var
        Host: TestPage "LT PRH Card HH";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MODALL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Card_HH_MODALL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Card_HH_MODALL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o1;c1 ;c1 ;c1 ;c1 ;c1 ;c1 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('p1', 'B/NEW/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/10;D/NEW/11;F/NEW/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/B/NEW;H2/D/NEW;H2/F/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_Card_HH_MODALL(var Host: TestPage "LT PRH Card HH"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Card_HH_MODALL(var Host: TestPage "LT PRH Card HH") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Card_HH_MODALL(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Card_HH_INS()
    var
        Host: TestPage "LT PRH Card HH";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('INS');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Card_HH_INS(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Card_HH_INS(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o1;c1 ;c1 ;c1 ;c1 ;c1 ;c1 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('set log', 'r1 H;r1 H;c1 H;r1 H;r1 H;c1 H;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/OLD/11;F/OLD/14;H/NEW/9;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;r1 H;r1 H;c1 H;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/H/NEW;|13');
        Observer.Verify();
    end;

    local procedure Txt1_Card_HH_INS(var Host: TestPage "LT PRH Card HH"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Card_HH_INS(var Host: TestPage "LT PRH Card HH") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Card_HH_INS(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Card_HH_MOD()
    var
        Host: TestPage "LT PRH Card HH";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOD');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Card_HH_MOD(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Card_HH_MOD(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o1;c1 ;c1 ;c1 ;c1 ;c1 ;c1 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;r1 D;r1 D;c1 D;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/NEW/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/D/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_Card_HH_MOD(var Host: TestPage "LT PRH Card HH"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Card_HH_MOD(var Host: TestPage "LT PRH Card HH") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Card_HH_MOD(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Card_HH_DEL()
    var
        Host: TestPage "LT PRH Card HH";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('DEL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Card_HH_DEL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Card_HH_DEL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o1;c1 ;c1 ;c1 ;c1 ;c1 ;c1 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;r1 D;r1 D;c1 D;');
        Observer.Expect('p1', 'D/OLD/11');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'D/OLD/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;||11');
        Observer.Verify();
    end;

    local procedure Txt1_Card_HH_DEL(var Host: TestPage "LT PRH Card HH"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Card_HH_DEL(var Host: TestPage "LT PRH Card HH") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Card_HH_DEL(Host) + ';';
            until not Host.P1.Next();
    end;
}

codeunit 86065 "LT PRH Hidden ListPlus"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Head: Record "LT PRH Head";
        Line: Record "LT PRH Line";
        LineB: Record "LT PRH Line B";
        No: Code[20];
        Qty: Integer;
    begin
        LineB.DeleteAll();
        Line.DeleteAll();
        Head.DeleteAll();
        AddHead('H1', 'H1');
        AddHead('H2', 'L1');
        AddHead('H9', 'H9');
        foreach No in Numbers() do begin
            Line."Head No." := No;
            LineB."Head No." := No;
            Line."Group Code" := 'OLD';
            LineB."Group Code" := 'TWO';
            Qty += 10;
            Line.Book := 'B';
            Line.Qty := Qty;
            Line.Insert();
            Line.Book := 'D';
            Line.Qty := Qty + 1;
            Line.Insert();
            LineB.Book := 'B';
            LineB.Qty := Qty + 2;
            LineB.Insert();
            LineB.Book := 'D';
            LineB.Qty := Qty + 3;
            LineB.Insert();
            if true then begin
                Line.Book := 'F';
                Line.Qty := Qty + 4;
                Line.Insert();
                LineB.Book := 'F';
                LineB.Qty := Qty + 5;
                LineB.Insert();
            end;
        end;
        Commit();
        Log.Reset();
    end;

    local procedure Numbers() Result: List of [Code[20]]
    begin
        Result.Add('H2');
        Result.Add('H9');
        Result.Add('L1');
        Result.Add('L2');
    end;

    local procedure AddHead(No: Code[20]; LinkNo: Code[20])
    var
        Head: Record "LT PRH Head";
    begin
        Head."No." := No;
        Head."Link No." := LinkNo;
        Head.Insert();
    end;

    local procedure Stored() Result: Text
    var
        Head: Record "LT PRH Head";
        Line: Record "LT PRH Line";
    begin
        if Head.FindSet() then
            repeat
                Result += Head."No." + '>' + Head."Link No." + ';';
            until Head.Next() = 0;
        Result += '|';
        if Line.FindSet() then
            repeat
                if Line."Group Code" <> 'OLD' then
                    Result += Line."Head No." + '/' + Line.Book + '/' + Line."Group Code" + ';';
            until Line.Next() = 0;
        Result += '|' + Format(Line.Count());
    end;

    [Test]
    procedure LP_HS_MODALL()
    var
        Host: TestPage "LT PRH LP HS";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MODALL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_LP_HS_MODALL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_LP_HS_MODALL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/NEW/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/10;D/NEW/11;F/NEW/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/B/NEW;H2/D/NEW;H2/F/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_LP_HS_MODALL(var Host: TestPage "LT PRH LP HS"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_LP_HS_MODALL(var Host: TestPage "LT PRH LP HS") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_LP_HS_MODALL(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure LP_HS_INS()
    var
        Host: TestPage "LT PRH LP HS";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('INS');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_LP_HS_INS(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_LP_HS_INS(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 H;r1 H;c1 H;r2 H;r2 H;c2 H;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/OLD/11;F/OLD/14;H/NEW/9;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;r1 H;r1 H;c1 H;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/H/NEW;|13');
        Observer.Verify();
    end;

    local procedure Txt1_LP_HS_INS(var Host: TestPage "LT PRH LP HS"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_LP_HS_INS(var Host: TestPage "LT PRH LP HS") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_LP_HS_INS(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure LP_HS_MOD()
    var
        Host: TestPage "LT PRH LP HS";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOD');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_LP_HS_MOD(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_LP_HS_MOD(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;r2 D;r2 D;c2 D;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/NEW/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/D/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_LP_HS_MOD(var Host: TestPage "LT PRH LP HS"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_LP_HS_MOD(var Host: TestPage "LT PRH LP HS") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_LP_HS_MOD(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure LP_HS_DEL()
    var
        Host: TestPage "LT PRH LP HS";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('DEL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_LP_HS_DEL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_LP_HS_DEL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;r2 D;r2 D;c2 D;');
        Observer.Expect('p1', 'D/OLD/11');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'D/OLD/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;||11');
        Observer.Verify();
    end;

    local procedure Txt1_LP_HS_DEL(var Host: TestPage "LT PRH LP HS"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_LP_HS_DEL(var Host: TestPage "LT PRH LP HS") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_LP_HS_DEL(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure LP_HT_MODALL()
    var
        Host: TestPage "LT PRH LP HT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MODALL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_LP_HT_MODALL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_LP_HT_MODALL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('p1', 'B/NEW/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/10;D/NEW/11;F/NEW/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/B/NEW;H2/D/NEW;H2/F/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_LP_HT_MODALL(var Host: TestPage "LT PRH LP HT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_LP_HT_MODALL(var Host: TestPage "LT PRH LP HT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_LP_HT_MODALL(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure LP_HT_INS()
    var
        Host: TestPage "LT PRH LP HT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('INS');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_LP_HT_INS(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_LP_HT_INS(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 H;r1 H;c1 H;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/OLD/11;F/OLD/14;H/NEW/9;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;r1 H;r1 H;c1 H;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/H/NEW;|13');
        Observer.Verify();
    end;

    local procedure Txt1_LP_HT_INS(var Host: TestPage "LT PRH LP HT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_LP_HT_INS(var Host: TestPage "LT PRH LP HT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_LP_HT_INS(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure LP_HT_MOD()
    var
        Host: TestPage "LT PRH LP HT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOD');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_LP_HT_MOD(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_LP_HT_MOD(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/NEW/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/D/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_LP_HT_MOD(var Host: TestPage "LT PRH LP HT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_LP_HT_MOD(var Host: TestPage "LT PRH LP HT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_LP_HT_MOD(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure LP_HT_DEL()
    var
        Host: TestPage "LT PRH LP HT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('DEL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_LP_HT_DEL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_LP_HT_DEL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;');
        Observer.Expect('p1', 'D/OLD/11');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'D/OLD/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;||11');
        Observer.Verify();
    end;

    local procedure Txt1_LP_HT_DEL(var Host: TestPage "LT PRH LP HT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_LP_HT_DEL(var Host: TestPage "LT PRH LP HT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_LP_HT_DEL(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure LP_HH_MODALL()
    var
        Host: TestPage "LT PRH LP HH";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MODALL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_LP_HH_MODALL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_LP_HH_MODALL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o1;c1 ;c1 ;c1 ;c1 ;c1 ;c1 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('p1', 'B/NEW/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/10;D/NEW/11;F/NEW/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/B/NEW;H2/D/NEW;H2/F/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_LP_HH_MODALL(var Host: TestPage "LT PRH LP HH"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_LP_HH_MODALL(var Host: TestPage "LT PRH LP HH") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_LP_HH_MODALL(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure LP_HH_INS()
    var
        Host: TestPage "LT PRH LP HH";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('INS');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_LP_HH_INS(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_LP_HH_INS(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o1;c1 ;c1 ;c1 ;c1 ;c1 ;c1 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('set log', 'r1 H;r1 H;c1 H;r1 H;r1 H;c1 H;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/OLD/11;F/OLD/14;H/NEW/9;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;r1 H;r1 H;c1 H;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/H/NEW;|13');
        Observer.Verify();
    end;

    local procedure Txt1_LP_HH_INS(var Host: TestPage "LT PRH LP HH"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_LP_HH_INS(var Host: TestPage "LT PRH LP HH") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_LP_HH_INS(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure LP_HH_MOD()
    var
        Host: TestPage "LT PRH LP HH";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOD');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_LP_HH_MOD(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_LP_HH_MOD(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o1;c1 ;c1 ;c1 ;c1 ;c1 ;c1 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;r1 D;r1 D;c1 D;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/NEW/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/D/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_LP_HH_MOD(var Host: TestPage "LT PRH LP HH"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_LP_HH_MOD(var Host: TestPage "LT PRH LP HH") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_LP_HH_MOD(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure LP_HH_DEL()
    var
        Host: TestPage "LT PRH LP HH";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('DEL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_LP_HH_DEL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_LP_HH_DEL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o1;c1 ;c1 ;c1 ;c1 ;c1 ;c1 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;r1 D;r1 D;c1 D;');
        Observer.Expect('p1', 'D/OLD/11');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'D/OLD/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;||11');
        Observer.Verify();
    end;

    local procedure Txt1_LP_HH_DEL(var Host: TestPage "LT PRH LP HH"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_LP_HH_DEL(var Host: TestPage "LT PRH LP HH") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_LP_HH_DEL(Host) + ';';
            until not Host.P1.Next();
    end;
}

codeunit 86066 "LT PRH Hidden Worksheet"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Head: Record "LT PRH Head";
        Line: Record "LT PRH Line";
        LineB: Record "LT PRH Line B";
        No: Code[20];
        Qty: Integer;
    begin
        LineB.DeleteAll();
        Line.DeleteAll();
        Head.DeleteAll();
        AddHead('H1', 'H1');
        AddHead('H2', 'L1');
        AddHead('H9', 'H9');
        foreach No in Numbers() do begin
            Line."Head No." := No;
            LineB."Head No." := No;
            Line."Group Code" := 'OLD';
            LineB."Group Code" := 'TWO';
            Qty += 10;
            Line.Book := 'B';
            Line.Qty := Qty;
            Line.Insert();
            Line.Book := 'D';
            Line.Qty := Qty + 1;
            Line.Insert();
            LineB.Book := 'B';
            LineB.Qty := Qty + 2;
            LineB.Insert();
            LineB.Book := 'D';
            LineB.Qty := Qty + 3;
            LineB.Insert();
            if true then begin
                Line.Book := 'F';
                Line.Qty := Qty + 4;
                Line.Insert();
                LineB.Book := 'F';
                LineB.Qty := Qty + 5;
                LineB.Insert();
            end;
        end;
        Commit();
        Log.Reset();
    end;

    local procedure Numbers() Result: List of [Code[20]]
    begin
        Result.Add('H2');
        Result.Add('H9');
        Result.Add('L1');
        Result.Add('L2');
    end;

    local procedure AddHead(No: Code[20]; LinkNo: Code[20])
    var
        Head: Record "LT PRH Head";
    begin
        Head."No." := No;
        Head."Link No." := LinkNo;
        Head.Insert();
    end;

    local procedure Stored() Result: Text
    var
        Head: Record "LT PRH Head";
        Line: Record "LT PRH Line";
    begin
        if Head.FindSet() then
            repeat
                Result += Head."No." + '>' + Head."Link No." + ';';
            until Head.Next() = 0;
        Result += '|';
        if Line.FindSet() then
            repeat
                if Line."Group Code" <> 'OLD' then
                    Result += Line."Head No." + '/' + Line.Book + '/' + Line."Group Code" + ';';
            until Line.Next() = 0;
        Result += '|' + Format(Line.Count());
    end;

    [Test]
    procedure WS_HS_MODALL()
    var
        Host: TestPage "LT PRH WS HS";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MODALL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_WS_HS_MODALL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_WS_HS_MODALL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/NEW/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/10;D/NEW/11;F/NEW/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/B/NEW;H2/D/NEW;H2/F/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_WS_HS_MODALL(var Host: TestPage "LT PRH WS HS"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_WS_HS_MODALL(var Host: TestPage "LT PRH WS HS") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_WS_HS_MODALL(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure WS_HS_INS()
    var
        Host: TestPage "LT PRH WS HS";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('INS');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_WS_HS_INS(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_WS_HS_INS(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 H;r1 H;c1 H;r2 H;r2 H;c2 H;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/OLD/11;F/OLD/14;H/NEW/9;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;r1 H;r1 H;c1 H;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/H/NEW;|13');
        Observer.Verify();
    end;

    local procedure Txt1_WS_HS_INS(var Host: TestPage "LT PRH WS HS"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_WS_HS_INS(var Host: TestPage "LT PRH WS HS") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_WS_HS_INS(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure WS_HS_MOD()
    var
        Host: TestPage "LT PRH WS HS";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOD');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_WS_HS_MOD(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_WS_HS_MOD(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;r2 D;r2 D;c2 D;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/NEW/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/D/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_WS_HS_MOD(var Host: TestPage "LT PRH WS HS"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_WS_HS_MOD(var Host: TestPage "LT PRH WS HS") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_WS_HS_MOD(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure WS_HS_DEL()
    var
        Host: TestPage "LT PRH WS HS";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('DEL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_WS_HS_DEL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_WS_HS_DEL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;r2 D;r2 D;c2 D;');
        Observer.Expect('p1', 'D/OLD/11');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'D/OLD/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;||11');
        Observer.Verify();
    end;

    local procedure Txt1_WS_HS_DEL(var Host: TestPage "LT PRH WS HS"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_WS_HS_DEL(var Host: TestPage "LT PRH WS HS") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_WS_HS_DEL(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure WS_HT_MODALL()
    var
        Host: TestPage "LT PRH WS HT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MODALL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_WS_HT_MODALL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_WS_HT_MODALL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('p1', 'B/NEW/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/10;D/NEW/11;F/NEW/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/B/NEW;H2/D/NEW;H2/F/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_WS_HT_MODALL(var Host: TestPage "LT PRH WS HT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_WS_HT_MODALL(var Host: TestPage "LT PRH WS HT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_WS_HT_MODALL(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure WS_HT_INS()
    var
        Host: TestPage "LT PRH WS HT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('INS');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_WS_HT_INS(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_WS_HT_INS(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 H;r1 H;c1 H;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/OLD/11;F/OLD/14;H/NEW/9;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;r1 H;r1 H;c1 H;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/H/NEW;|13');
        Observer.Verify();
    end;

    local procedure Txt1_WS_HT_INS(var Host: TestPage "LT PRH WS HT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_WS_HT_INS(var Host: TestPage "LT PRH WS HT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_WS_HT_INS(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure WS_HT_MOD()
    var
        Host: TestPage "LT PRH WS HT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOD');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_WS_HT_MOD(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_WS_HT_MOD(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/NEW/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/D/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_WS_HT_MOD(var Host: TestPage "LT PRH WS HT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_WS_HT_MOD(var Host: TestPage "LT PRH WS HT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_WS_HT_MOD(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure WS_HT_DEL()
    var
        Host: TestPage "LT PRH WS HT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('DEL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_WS_HT_DEL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_WS_HT_DEL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;');
        Observer.Expect('p1', 'D/OLD/11');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'D/OLD/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;||11');
        Observer.Verify();
    end;

    local procedure Txt1_WS_HT_DEL(var Host: TestPage "LT PRH WS HT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_WS_HT_DEL(var Host: TestPage "LT PRH WS HT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_WS_HT_DEL(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure WS_HH_MODALL()
    var
        Host: TestPage "LT PRH WS HH";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MODALL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_WS_HH_MODALL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_WS_HH_MODALL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o1;c1 ;c1 ;c1 ;c1 ;c1 ;c1 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('p1', 'B/NEW/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/10;D/NEW/11;F/NEW/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/B/NEW;H2/D/NEW;H2/F/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_WS_HH_MODALL(var Host: TestPage "LT PRH WS HH"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_WS_HH_MODALL(var Host: TestPage "LT PRH WS HH") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_WS_HH_MODALL(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure WS_HH_INS()
    var
        Host: TestPage "LT PRH WS HH";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('INS');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_WS_HH_INS(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_WS_HH_INS(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o1;c1 ;c1 ;c1 ;c1 ;c1 ;c1 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('set log', 'r1 H;r1 H;c1 H;r1 H;r1 H;c1 H;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/OLD/11;F/OLD/14;H/NEW/9;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;r1 H;r1 H;c1 H;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/H/NEW;|13');
        Observer.Verify();
    end;

    local procedure Txt1_WS_HH_INS(var Host: TestPage "LT PRH WS HH"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_WS_HH_INS(var Host: TestPage "LT PRH WS HH") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_WS_HH_INS(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure WS_HH_MOD()
    var
        Host: TestPage "LT PRH WS HH";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOD');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_WS_HH_MOD(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_WS_HH_MOD(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o1;c1 ;c1 ;c1 ;c1 ;c1 ;c1 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;r1 D;r1 D;c1 D;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/NEW/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/D/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_WS_HH_MOD(var Host: TestPage "LT PRH WS HH"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_WS_HH_MOD(var Host: TestPage "LT PRH WS HH") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_WS_HH_MOD(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure WS_HH_DEL()
    var
        Host: TestPage "LT PRH WS HH";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('DEL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_WS_HH_DEL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_WS_HH_DEL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o1;c1 ;c1 ;c1 ;c1 ;c1 ;c1 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;r1 D;r1 D;c1 D;');
        Observer.Expect('p1', 'D/OLD/11');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'D/OLD/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;||11');
        Observer.Verify();
    end;

    local procedure Txt1_WS_HH_DEL(var Host: TestPage "LT PRH WS HH"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_WS_HH_DEL(var Host: TestPage "LT PRH WS HH") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_WS_HH_DEL(Host) + ';';
            until not Host.P1.Next();
    end;
}

codeunit 86067 "LT PRH Hidden Document"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Head: Record "LT PRH Head";
        Line: Record "LT PRH Line";
        LineB: Record "LT PRH Line B";
        No: Code[20];
        Qty: Integer;
    begin
        LineB.DeleteAll();
        Line.DeleteAll();
        Head.DeleteAll();
        AddHead('H1', 'H1');
        AddHead('H2', 'L1');
        AddHead('H9', 'H9');
        foreach No in Numbers() do begin
            Line."Head No." := No;
            LineB."Head No." := No;
            Line."Group Code" := 'OLD';
            LineB."Group Code" := 'TWO';
            Qty += 10;
            Line.Book := 'B';
            Line.Qty := Qty;
            Line.Insert();
            Line.Book := 'D';
            Line.Qty := Qty + 1;
            Line.Insert();
            LineB.Book := 'B';
            LineB.Qty := Qty + 2;
            LineB.Insert();
            LineB.Book := 'D';
            LineB.Qty := Qty + 3;
            LineB.Insert();
            if true then begin
                Line.Book := 'F';
                Line.Qty := Qty + 4;
                Line.Insert();
                LineB.Book := 'F';
                LineB.Qty := Qty + 5;
                LineB.Insert();
            end;
        end;
        Commit();
        Log.Reset();
    end;

    local procedure Numbers() Result: List of [Code[20]]
    begin
        Result.Add('H2');
        Result.Add('H9');
        Result.Add('L1');
        Result.Add('L2');
    end;

    local procedure AddHead(No: Code[20]; LinkNo: Code[20])
    var
        Head: Record "LT PRH Head";
    begin
        Head."No." := No;
        Head."Link No." := LinkNo;
        Head.Insert();
    end;

    local procedure Stored() Result: Text
    var
        Head: Record "LT PRH Head";
        Line: Record "LT PRH Line";
    begin
        if Head.FindSet() then
            repeat
                Result += Head."No." + '>' + Head."Link No." + ';';
            until Head.Next() = 0;
        Result += '|';
        if Line.FindSet() then
            repeat
                if Line."Group Code" <> 'OLD' then
                    Result += Line."Head No." + '/' + Line.Book + '/' + Line."Group Code" + ';';
            until Line.Next() = 0;
        Result += '|' + Format(Line.Count());
    end;

    [Test]
    procedure Doc_HS_MODALL()
    var
        Host: TestPage "LT PRH Doc HS";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MODALL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_HS_MODALL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_HS_MODALL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/NEW/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/10;D/NEW/11;F/NEW/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/B/NEW;H2/D/NEW;H2/F/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_HS_MODALL(var Host: TestPage "LT PRH Doc HS"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_HS_MODALL(var Host: TestPage "LT PRH Doc HS") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_HS_MODALL(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Doc_HS_INS()
    var
        Host: TestPage "LT PRH Doc HS";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('INS');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_HS_INS(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_HS_INS(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 H;r1 H;c1 H;r2 H;r2 H;c2 H;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/OLD/11;F/OLD/14;H/NEW/9;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;r1 H;r1 H;c1 H;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/H/NEW;|13');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_HS_INS(var Host: TestPage "LT PRH Doc HS"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_HS_INS(var Host: TestPage "LT PRH Doc HS") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_HS_INS(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Doc_HS_MOD()
    var
        Host: TestPage "LT PRH Doc HS";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOD');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_HS_MOD(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_HS_MOD(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;r2 D;r2 D;c2 D;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/NEW/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/D/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_HS_MOD(var Host: TestPage "LT PRH Doc HS"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_HS_MOD(var Host: TestPage "LT PRH Doc HS") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_HS_MOD(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Doc_HS_DEL()
    var
        Host: TestPage "LT PRH Doc HS";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('DEL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_HS_DEL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_HS_DEL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;r2 D;r2 D;c2 D;');
        Observer.Expect('p1', 'D/OLD/11');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'D/OLD/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;||11');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_HS_DEL(var Host: TestPage "LT PRH Doc HS"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_HS_DEL(var Host: TestPage "LT PRH Doc HS") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_HS_DEL(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Doc_HT_MODALL()
    var
        Host: TestPage "LT PRH Doc HT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MODALL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_HT_MODALL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_HT_MODALL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('p1', 'B/NEW/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/10;D/NEW/11;F/NEW/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/B/NEW;H2/D/NEW;H2/F/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_HT_MODALL(var Host: TestPage "LT PRH Doc HT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_HT_MODALL(var Host: TestPage "LT PRH Doc HT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_HT_MODALL(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Doc_HT_INS()
    var
        Host: TestPage "LT PRH Doc HT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('INS');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_HT_INS(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_HT_INS(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 H;r1 H;c1 H;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/OLD/11;F/OLD/14;H/NEW/9;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;r1 H;r1 H;c1 H;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/H/NEW;|13');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_HT_INS(var Host: TestPage "LT PRH Doc HT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_HT_INS(var Host: TestPage "LT PRH Doc HT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_HT_INS(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Doc_HT_MOD()
    var
        Host: TestPage "LT PRH Doc HT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOD');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_HT_MOD(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_HT_MOD(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/NEW/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/D/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_HT_MOD(var Host: TestPage "LT PRH Doc HT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_HT_MOD(var Host: TestPage "LT PRH Doc HT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_HT_MOD(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Doc_HT_DEL()
    var
        Host: TestPage "LT PRH Doc HT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('DEL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_HT_DEL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_HT_DEL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r2 B;r2 D;r2 F;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;');
        Observer.Expect('p1', 'D/OLD/11');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'D/OLD/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;||11');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_HT_DEL(var Host: TestPage "LT PRH Doc HT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_HT_DEL(var Host: TestPage "LT PRH Doc HT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_HT_DEL(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Doc_HH_MODALL()
    var
        Host: TestPage "LT PRH Doc HH";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MODALL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_HH_MODALL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_HH_MODALL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o1;c1 ;c1 ;c1 ;c1 ;c1 ;c1 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('p1', 'B/NEW/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/10;D/NEW/11;F/NEW/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/B/NEW;H2/D/NEW;H2/F/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_HH_MODALL(var Host: TestPage "LT PRH Doc HH"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_HH_MODALL(var Host: TestPage "LT PRH Doc HH") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_HH_MODALL(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Doc_HH_INS()
    var
        Host: TestPage "LT PRH Doc HH";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('INS');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_HH_INS(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_HH_INS(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o1;c1 ;c1 ;c1 ;c1 ;c1 ;c1 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('set log', 'r1 H;r1 H;c1 H;r1 H;r1 H;c1 H;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/OLD/11;F/OLD/14;H/NEW/9;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;r1 H;r1 H;c1 H;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/H/NEW;|13');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_HH_INS(var Host: TestPage "LT PRH Doc HH"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_HH_INS(var Host: TestPage "LT PRH Doc HH") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_HH_INS(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Doc_HH_MOD()
    var
        Host: TestPage "LT PRH Doc HH";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOD');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_HH_MOD(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_HH_MOD(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o1;c1 ;c1 ;c1 ;c1 ;c1 ;c1 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;r1 D;r1 D;c1 D;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/NEW/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/D/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_HH_MOD(var Host: TestPage "LT PRH Doc HH"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_HH_MOD(var Host: TestPage "LT PRH Doc HH") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_HH_MOD(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Doc_HH_DEL()
    var
        Host: TestPage "LT PRH Doc HH";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('DEL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_HH_DEL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_HH_DEL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o1;c1 ;c1 ;c1 ;c1 ;c1 ;c1 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;r1 D;r1 D;c1 D;');
        Observer.Expect('p1', 'D/OLD/11');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'D/OLD/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;||11');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_HH_DEL(var Host: TestPage "LT PRH Doc HH"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_HH_DEL(var Host: TestPage "LT PRH Doc HH") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_HH_DEL(Host) + ';';
            until not Host.P1.Next();
    end;
}

codeunit 86068 "LT PRH Document One"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Head: Record "LT PRH Head";
        Line: Record "LT PRH Line";
        LineB: Record "LT PRH Line B";
        No: Code[20];
        Qty: Integer;
    begin
        LineB.DeleteAll();
        Line.DeleteAll();
        Head.DeleteAll();
        AddHead('H1', 'H1');
        AddHead('H2', 'L1');
        AddHead('H9', 'H9');
        foreach No in Numbers() do begin
            Line."Head No." := No;
            LineB."Head No." := No;
            Line."Group Code" := 'OLD';
            LineB."Group Code" := 'TWO';
            Qty += 10;
            Line.Book := 'B';
            Line.Qty := Qty;
            Line.Insert();
            Line.Book := 'D';
            Line.Qty := Qty + 1;
            Line.Insert();
            LineB.Book := 'B';
            LineB.Qty := Qty + 2;
            LineB.Insert();
            LineB.Book := 'D';
            LineB.Qty := Qty + 3;
            LineB.Insert();
            if true then begin
                Line.Book := 'F';
                Line.Qty := Qty + 4;
                Line.Insert();
                LineB.Book := 'F';
                LineB.Qty := Qty + 5;
                LineB.Insert();
            end;
        end;
        Commit();
        Log.Reset();
    end;

    local procedure Numbers() Result: List of [Code[20]]
    begin
        Result.Add('H2');
        Result.Add('H9');
        Result.Add('L1');
        Result.Add('L2');
    end;

    local procedure AddHead(No: Code[20]; LinkNo: Code[20])
    var
        Head: Record "LT PRH Head";
    begin
        Head."No." := No;
        Head."Link No." := LinkNo;
        Head.Insert();
    end;

    local procedure Stored() Result: Text
    var
        Head: Record "LT PRH Head";
        Line: Record "LT PRH Line";
    begin
        if Head.FindSet() then
            repeat
                Result += Head."No." + '>' + Head."Link No." + ';';
            until Head.Next() = 0;
        Result += '|';
        if Line.FindSet() then
            repeat
                if Line."Group Code" <> 'OLD' then
                    Result += Line."Head No." + '/' + Line.Book + '/' + Line."Group Code" + ';';
            until Line.Next() = 0;
        Result += '|' + Format(Line.Count());
    end;

    [Test]
    procedure Doc_One_MODALL()
    var
        Host: TestPage "LT PRH Doc One";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MODALL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_One_MODALL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_One_MODALL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;c1 ;c1 ;c1 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('p1', 'B/NEW/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/10;D/NEW/11;F/NEW/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/B/NEW;H2/D/NEW;H2/F/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_One_MODALL(var Host: TestPage "LT PRH Doc One"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_One_MODALL(var Host: TestPage "LT PRH Doc One") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_One_MODALL(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Doc_One_INS()
    var
        Host: TestPage "LT PRH Doc One";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('INS');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_One_INS(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_One_INS(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;c1 ;c1 ;c1 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('set log', 'r1 H;r1 H;c1 H;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/OLD/11;F/OLD/14;H/NEW/9;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;r1 F;r1 F;c1 F;r1 H;r1 H;c1 H;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/H/NEW;|13');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_One_INS(var Host: TestPage "LT PRH Doc One"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_One_INS(var Host: TestPage "LT PRH Doc One") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_One_INS(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Doc_One_MOD()
    var
        Host: TestPage "LT PRH Doc One";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOD');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_One_MOD(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_One_MOD(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;c1 ;c1 ;c1 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;');
        Observer.Expect('p1', 'B/OLD/10');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/10;D/NEW/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 D;c1 D;r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|H2/D/NEW;|12');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_One_MOD(var Host: TestPage "LT PRH Doc One"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_One_MOD(var Host: TestPage "LT PRH Doc One") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_One_MOD(Host) + ';';
            until not Host.P1.Next();
    end;

    [Test]
    procedure Doc_One_DEL()
    var
        Host: TestPage "LT PRH Doc One";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('DEL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_One_DEL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_One_DEL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;c1 ;c1 ;c1 ;r1 B;r1 D;r1 F;r1 B;r1 B;c1 B;');
        Observer.Expect('set log', 'r1 D;r1 D;c1 D;');
        Observer.Expect('p1', 'D/OLD/11');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'D/OLD/11;F/OLD/14;//0;');
        Observer.Expect('p1 rlog', 'r1 F;r1 F;c1 F;c1 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;||11');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_One_DEL(var Host: TestPage "LT PRH Doc One"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_One_DEL(var Host: TestPage "LT PRH Doc One") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_One_DEL(Host) + ';';
            until not Host.P1.Next();
    end;
}

codeunit 86069 "LT PRH Relinked Card"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Head: Record "LT PRH Head";
        Line: Record "LT PRH Line";
        LineB: Record "LT PRH Line B";
        No: Code[20];
        Qty: Integer;
    begin
        LineB.DeleteAll();
        Line.DeleteAll();
        Head.DeleteAll();
        AddHead('H1', 'H1');
        AddHead('H2', 'L1');
        AddHead('H9', 'H9');
        foreach No in Numbers() do begin
            Line."Head No." := No;
            LineB."Head No." := No;
            Line."Group Code" := 'OLD';
            LineB."Group Code" := 'TWO';
            Qty += 10;
            Line.Book := 'B';
            Line.Qty := Qty;
            Line.Insert();
            Line.Book := 'D';
            Line.Qty := Qty + 1;
            Line.Insert();
            LineB.Book := 'B';
            LineB.Qty := Qty + 2;
            LineB.Insert();
            LineB.Book := 'D';
            LineB.Qty := Qty + 3;
            LineB.Insert();
            if false then begin
                Line.Book := 'F';
                Line.Qty := Qty + 4;
                Line.Insert();
                LineB.Book := 'F';
                LineB.Qty := Qty + 5;
                LineB.Insert();
            end;
        end;
        Commit();
        Log.Reset();
    end;

    local procedure Numbers() Result: List of [Code[20]]
    begin
        Result.Add('H2');
        Result.Add('H9');
        Result.Add('L1');
        Result.Add('L2');
    end;

    local procedure AddHead(No: Code[20]; LinkNo: Code[20])
    var
        Head: Record "LT PRH Head";
    begin
        Head."No." := No;
        Head."Link No." := LinkNo;
        Head.Insert();
    end;

    local procedure Stored() Result: Text
    var
        Head: Record "LT PRH Head";
        Line: Record "LT PRH Line";
    begin
        if Head.FindSet() then
            repeat
                Result += Head."No." + '>' + Head."Link No." + ';';
            until Head.Next() = 0;
        Result += '|';
        if Line.FindSet() then
            repeat
                if Line."Group Code" <> 'OLD' then
                    Result += Line."Head No." + '/' + Line.Book + '/' + Line."Group Code" + ';';
            until Line.Next() = 0;
        Result += '|' + Format(Line.Count());
    end;

    [Test]
    procedure Card_NK_LALL()
    var
        Host: TestPage "LT PRH Card NK";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('LALL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Card_NK_LALL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Card_NK_LALL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_Card_NK_LALL(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_Card_NK_LALL(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/NEW/30');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/30;D/NEW/31;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/NEW/30');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/NEW/30;D/NEW/31;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|L1/B/NEW;L1/D/NEW;|8');
        Observer.Verify();
    end;

    local procedure Txt1_Card_NK_LALL(var Host: TestPage "LT PRH Card NK"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Card_NK_LALL(var Host: TestPage "LT PRH Card NK") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Card_NK_LALL(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_Card_NK_LALL(var Host: TestPage "LT PRH Card NK"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_Card_NK_LALL(var Host: TestPage "LT PRH Card NK") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_Card_NK_LALL(Host) + ';';
            until not Host.P2.Next();
    end;

    [Test]
    procedure Card_NK_MOVENEW()
    var
        Host: TestPage "LT PRH Card NK";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOVENEW');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Card_NK_MOVENEW(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Card_NK_MOVENEW(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_Card_NK_MOVENEW(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_Card_NK_MOVENEW(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/NEW/40');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/40;D/NEW/41;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/NEW/40');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/NEW/40;D/NEW/41;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L2;H9>H9;|L2/B/NEW;L2/D/NEW;|8');
        Observer.Verify();
    end;

    local procedure Txt1_Card_NK_MOVENEW(var Host: TestPage "LT PRH Card NK"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Card_NK_MOVENEW(var Host: TestPage "LT PRH Card NK") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Card_NK_MOVENEW(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_Card_NK_MOVENEW(var Host: TestPage "LT PRH Card NK"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_Card_NK_MOVENEW(var Host: TestPage "LT PRH Card NK") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_Card_NK_MOVENEW(Host) + ';';
            until not Host.P2.Next();
    end;

    [Test]
    procedure Card_NK_MOVEOLD()
    var
        Host: TestPage "LT PRH Card NK";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOVEOLD');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Card_NK_MOVEOLD(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Card_NK_MOVEOLD(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_Card_NK_MOVEOLD(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_Card_NK_MOVEOLD(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/OLD/40');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/40;D/OLD/41;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/OLD/40');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/OLD/40;D/OLD/41;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L2;H9>H9;|L1/B/NEW;L1/D/NEW;|8');
        Observer.Verify();
    end;

    local procedure Txt1_Card_NK_MOVEOLD(var Host: TestPage "LT PRH Card NK"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Card_NK_MOVEOLD(var Host: TestPage "LT PRH Card NK") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Card_NK_MOVEOLD(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_Card_NK_MOVEOLD(var Host: TestPage "LT PRH Card NK"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_Card_NK_MOVEOLD(var Host: TestPage "LT PRH Card NK") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_Card_NK_MOVEOLD(Host) + ';';
            until not Host.P2.Next();
    end;

    [Test]
    procedure Card_NK_MOVE()
    var
        Host: TestPage "LT PRH Card NK";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOVE');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Card_NK_MOVE(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Card_NK_MOVE(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_Card_NK_MOVE(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_Card_NK_MOVE(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/OLD/40');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/40;D/OLD/41;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/OLD/40');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/OLD/40;D/OLD/41;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L2;H9>H9;||8');
        Observer.Verify();
    end;

    local procedure Txt1_Card_NK_MOVE(var Host: TestPage "LT PRH Card NK"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Card_NK_MOVE(var Host: TestPage "LT PRH Card NK") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Card_NK_MOVE(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_Card_NK_MOVE(var Host: TestPage "LT PRH Card NK"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_Card_NK_MOVE(var Host: TestPage "LT PRH Card NK") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_Card_NK_MOVE(Host) + ';';
            until not Host.P2.Next();
    end;

    [Test]
    procedure Card_NKT_LALL()
    var
        Host: TestPage "LT PRH Card NKT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('LALL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Card_NKT_LALL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Card_NKT_LALL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_Card_NKT_LALL(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_Card_NKT_LALL(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;');
        Observer.Expect('p1', 'B/NEW/30');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/30;D/NEW/31;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/TWO/32');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/TWO/32;D/TWO/33;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|L1/B/NEW;L1/D/NEW;|8');
        Observer.Verify();
    end;

    local procedure Txt1_Card_NKT_LALL(var Host: TestPage "LT PRH Card NKT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Card_NKT_LALL(var Host: TestPage "LT PRH Card NKT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Card_NKT_LALL(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_Card_NKT_LALL(var Host: TestPage "LT PRH Card NKT"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_Card_NKT_LALL(var Host: TestPage "LT PRH Card NKT") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_Card_NKT_LALL(Host) + ';';
            until not Host.P2.Next();
    end;

    [Test]
    procedure Card_NKT_MOVENEW()
    var
        Host: TestPage "LT PRH Card NKT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOVENEW');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Card_NKT_MOVENEW(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Card_NKT_MOVENEW(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_Card_NKT_MOVENEW(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_Card_NKT_MOVENEW(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/NEW/40');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/40;D/NEW/41;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/TWO/42');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/TWO/42;D/TWO/43;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L2;H9>H9;|L2/B/NEW;L2/D/NEW;|8');
        Observer.Verify();
    end;

    local procedure Txt1_Card_NKT_MOVENEW(var Host: TestPage "LT PRH Card NKT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Card_NKT_MOVENEW(var Host: TestPage "LT PRH Card NKT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Card_NKT_MOVENEW(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_Card_NKT_MOVENEW(var Host: TestPage "LT PRH Card NKT"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_Card_NKT_MOVENEW(var Host: TestPage "LT PRH Card NKT") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_Card_NKT_MOVENEW(Host) + ';';
            until not Host.P2.Next();
    end;
}

codeunit 86070 "LT PRH Relinked ListPlus"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Head: Record "LT PRH Head";
        Line: Record "LT PRH Line";
        LineB: Record "LT PRH Line B";
        No: Code[20];
        Qty: Integer;
    begin
        LineB.DeleteAll();
        Line.DeleteAll();
        Head.DeleteAll();
        AddHead('H1', 'H1');
        AddHead('H2', 'L1');
        AddHead('H9', 'H9');
        foreach No in Numbers() do begin
            Line."Head No." := No;
            LineB."Head No." := No;
            Line."Group Code" := 'OLD';
            LineB."Group Code" := 'TWO';
            Qty += 10;
            Line.Book := 'B';
            Line.Qty := Qty;
            Line.Insert();
            Line.Book := 'D';
            Line.Qty := Qty + 1;
            Line.Insert();
            LineB.Book := 'B';
            LineB.Qty := Qty + 2;
            LineB.Insert();
            LineB.Book := 'D';
            LineB.Qty := Qty + 3;
            LineB.Insert();
            if false then begin
                Line.Book := 'F';
                Line.Qty := Qty + 4;
                Line.Insert();
                LineB.Book := 'F';
                LineB.Qty := Qty + 5;
                LineB.Insert();
            end;
        end;
        Commit();
        Log.Reset();
    end;

    local procedure Numbers() Result: List of [Code[20]]
    begin
        Result.Add('H2');
        Result.Add('H9');
        Result.Add('L1');
        Result.Add('L2');
    end;

    local procedure AddHead(No: Code[20]; LinkNo: Code[20])
    var
        Head: Record "LT PRH Head";
    begin
        Head."No." := No;
        Head."Link No." := LinkNo;
        Head.Insert();
    end;

    local procedure Stored() Result: Text
    var
        Head: Record "LT PRH Head";
        Line: Record "LT PRH Line";
    begin
        if Head.FindSet() then
            repeat
                Result += Head."No." + '>' + Head."Link No." + ';';
            until Head.Next() = 0;
        Result += '|';
        if Line.FindSet() then
            repeat
                if Line."Group Code" <> 'OLD' then
                    Result += Line."Head No." + '/' + Line.Book + '/' + Line."Group Code" + ';';
            until Line.Next() = 0;
        Result += '|' + Format(Line.Count());
    end;

    [Test]
    procedure LP_NK_LALL()
    var
        Host: TestPage "LT PRH LP NK";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('LALL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_LP_NK_LALL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_LP_NK_LALL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_LP_NK_LALL(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_LP_NK_LALL(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/NEW/30');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/30;D/NEW/31;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/NEW/30');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/NEW/30;D/NEW/31;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|L1/B/NEW;L1/D/NEW;|8');
        Observer.Verify();
    end;

    local procedure Txt1_LP_NK_LALL(var Host: TestPage "LT PRH LP NK"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_LP_NK_LALL(var Host: TestPage "LT PRH LP NK") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_LP_NK_LALL(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_LP_NK_LALL(var Host: TestPage "LT PRH LP NK"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_LP_NK_LALL(var Host: TestPage "LT PRH LP NK") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_LP_NK_LALL(Host) + ';';
            until not Host.P2.Next();
    end;

    [Test]
    procedure LP_NK_MOVENEW()
    var
        Host: TestPage "LT PRH LP NK";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOVENEW');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_LP_NK_MOVENEW(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_LP_NK_MOVENEW(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_LP_NK_MOVENEW(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_LP_NK_MOVENEW(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/NEW/40');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/40;D/NEW/41;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/NEW/40');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/NEW/40;D/NEW/41;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L2;H9>H9;|L2/B/NEW;L2/D/NEW;|8');
        Observer.Verify();
    end;

    local procedure Txt1_LP_NK_MOVENEW(var Host: TestPage "LT PRH LP NK"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_LP_NK_MOVENEW(var Host: TestPage "LT PRH LP NK") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_LP_NK_MOVENEW(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_LP_NK_MOVENEW(var Host: TestPage "LT PRH LP NK"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_LP_NK_MOVENEW(var Host: TestPage "LT PRH LP NK") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_LP_NK_MOVENEW(Host) + ';';
            until not Host.P2.Next();
    end;

    [Test]
    procedure LP_NK_MOVEOLD()
    var
        Host: TestPage "LT PRH LP NK";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOVEOLD');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_LP_NK_MOVEOLD(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_LP_NK_MOVEOLD(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_LP_NK_MOVEOLD(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_LP_NK_MOVEOLD(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/OLD/40');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/40;D/OLD/41;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/OLD/40');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/OLD/40;D/OLD/41;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L2;H9>H9;|L1/B/NEW;L1/D/NEW;|8');
        Observer.Verify();
    end;

    local procedure Txt1_LP_NK_MOVEOLD(var Host: TestPage "LT PRH LP NK"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_LP_NK_MOVEOLD(var Host: TestPage "LT PRH LP NK") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_LP_NK_MOVEOLD(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_LP_NK_MOVEOLD(var Host: TestPage "LT PRH LP NK"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_LP_NK_MOVEOLD(var Host: TestPage "LT PRH LP NK") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_LP_NK_MOVEOLD(Host) + ';';
            until not Host.P2.Next();
    end;

    [Test]
    procedure LP_NK_MOVE()
    var
        Host: TestPage "LT PRH LP NK";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOVE');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_LP_NK_MOVE(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_LP_NK_MOVE(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_LP_NK_MOVE(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_LP_NK_MOVE(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/OLD/40');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/40;D/OLD/41;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/OLD/40');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/OLD/40;D/OLD/41;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L2;H9>H9;||8');
        Observer.Verify();
    end;

    local procedure Txt1_LP_NK_MOVE(var Host: TestPage "LT PRH LP NK"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_LP_NK_MOVE(var Host: TestPage "LT PRH LP NK") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_LP_NK_MOVE(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_LP_NK_MOVE(var Host: TestPage "LT PRH LP NK"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_LP_NK_MOVE(var Host: TestPage "LT PRH LP NK") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_LP_NK_MOVE(Host) + ';';
            until not Host.P2.Next();
    end;

    [Test]
    procedure LP_NKT_LALL()
    var
        Host: TestPage "LT PRH LP NKT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('LALL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_LP_NKT_LALL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_LP_NKT_LALL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_LP_NKT_LALL(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_LP_NKT_LALL(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;');
        Observer.Expect('p1', 'B/NEW/30');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/30;D/NEW/31;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/TWO/32');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/TWO/32;D/TWO/33;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|L1/B/NEW;L1/D/NEW;|8');
        Observer.Verify();
    end;

    local procedure Txt1_LP_NKT_LALL(var Host: TestPage "LT PRH LP NKT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_LP_NKT_LALL(var Host: TestPage "LT PRH LP NKT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_LP_NKT_LALL(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_LP_NKT_LALL(var Host: TestPage "LT PRH LP NKT"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_LP_NKT_LALL(var Host: TestPage "LT PRH LP NKT") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_LP_NKT_LALL(Host) + ';';
            until not Host.P2.Next();
    end;

    [Test]
    procedure LP_NKT_MOVENEW()
    var
        Host: TestPage "LT PRH LP NKT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOVENEW');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_LP_NKT_MOVENEW(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_LP_NKT_MOVENEW(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_LP_NKT_MOVENEW(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_LP_NKT_MOVENEW(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/NEW/40');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/40;D/NEW/41;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/TWO/42');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/TWO/42;D/TWO/43;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L2;H9>H9;|L2/B/NEW;L2/D/NEW;|8');
        Observer.Verify();
    end;

    local procedure Txt1_LP_NKT_MOVENEW(var Host: TestPage "LT PRH LP NKT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_LP_NKT_MOVENEW(var Host: TestPage "LT PRH LP NKT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_LP_NKT_MOVENEW(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_LP_NKT_MOVENEW(var Host: TestPage "LT PRH LP NKT"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_LP_NKT_MOVENEW(var Host: TestPage "LT PRH LP NKT") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_LP_NKT_MOVENEW(Host) + ';';
            until not Host.P2.Next();
    end;
}

codeunit 86071 "LT PRH Relinked Worksheet"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Head: Record "LT PRH Head";
        Line: Record "LT PRH Line";
        LineB: Record "LT PRH Line B";
        No: Code[20];
        Qty: Integer;
    begin
        LineB.DeleteAll();
        Line.DeleteAll();
        Head.DeleteAll();
        AddHead('H1', 'H1');
        AddHead('H2', 'L1');
        AddHead('H9', 'H9');
        foreach No in Numbers() do begin
            Line."Head No." := No;
            LineB."Head No." := No;
            Line."Group Code" := 'OLD';
            LineB."Group Code" := 'TWO';
            Qty += 10;
            Line.Book := 'B';
            Line.Qty := Qty;
            Line.Insert();
            Line.Book := 'D';
            Line.Qty := Qty + 1;
            Line.Insert();
            LineB.Book := 'B';
            LineB.Qty := Qty + 2;
            LineB.Insert();
            LineB.Book := 'D';
            LineB.Qty := Qty + 3;
            LineB.Insert();
            if false then begin
                Line.Book := 'F';
                Line.Qty := Qty + 4;
                Line.Insert();
                LineB.Book := 'F';
                LineB.Qty := Qty + 5;
                LineB.Insert();
            end;
        end;
        Commit();
        Log.Reset();
    end;

    local procedure Numbers() Result: List of [Code[20]]
    begin
        Result.Add('H2');
        Result.Add('H9');
        Result.Add('L1');
        Result.Add('L2');
    end;

    local procedure AddHead(No: Code[20]; LinkNo: Code[20])
    var
        Head: Record "LT PRH Head";
    begin
        Head."No." := No;
        Head."Link No." := LinkNo;
        Head.Insert();
    end;

    local procedure Stored() Result: Text
    var
        Head: Record "LT PRH Head";
        Line: Record "LT PRH Line";
    begin
        if Head.FindSet() then
            repeat
                Result += Head."No." + '>' + Head."Link No." + ';';
            until Head.Next() = 0;
        Result += '|';
        if Line.FindSet() then
            repeat
                if Line."Group Code" <> 'OLD' then
                    Result += Line."Head No." + '/' + Line.Book + '/' + Line."Group Code" + ';';
            until Line.Next() = 0;
        Result += '|' + Format(Line.Count());
    end;

    [Test]
    procedure WS_NK_LALL()
    var
        Host: TestPage "LT PRH WS NK";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('LALL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_WS_NK_LALL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_WS_NK_LALL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_WS_NK_LALL(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_WS_NK_LALL(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/NEW/30');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/30;D/NEW/31;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/NEW/30');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/NEW/30;D/NEW/31;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|L1/B/NEW;L1/D/NEW;|8');
        Observer.Verify();
    end;

    local procedure Txt1_WS_NK_LALL(var Host: TestPage "LT PRH WS NK"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_WS_NK_LALL(var Host: TestPage "LT PRH WS NK") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_WS_NK_LALL(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_WS_NK_LALL(var Host: TestPage "LT PRH WS NK"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_WS_NK_LALL(var Host: TestPage "LT PRH WS NK") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_WS_NK_LALL(Host) + ';';
            until not Host.P2.Next();
    end;

    [Test]
    procedure WS_NK_MOVENEW()
    var
        Host: TestPage "LT PRH WS NK";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOVENEW');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_WS_NK_MOVENEW(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_WS_NK_MOVENEW(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_WS_NK_MOVENEW(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_WS_NK_MOVENEW(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/NEW/40');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/40;D/NEW/41;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/NEW/40');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/NEW/40;D/NEW/41;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L2;H9>H9;|L2/B/NEW;L2/D/NEW;|8');
        Observer.Verify();
    end;

    local procedure Txt1_WS_NK_MOVENEW(var Host: TestPage "LT PRH WS NK"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_WS_NK_MOVENEW(var Host: TestPage "LT PRH WS NK") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_WS_NK_MOVENEW(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_WS_NK_MOVENEW(var Host: TestPage "LT PRH WS NK"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_WS_NK_MOVENEW(var Host: TestPage "LT PRH WS NK") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_WS_NK_MOVENEW(Host) + ';';
            until not Host.P2.Next();
    end;

    [Test]
    procedure WS_NK_MOVEOLD()
    var
        Host: TestPage "LT PRH WS NK";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOVEOLD');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_WS_NK_MOVEOLD(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_WS_NK_MOVEOLD(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_WS_NK_MOVEOLD(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_WS_NK_MOVEOLD(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/OLD/40');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/40;D/OLD/41;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/OLD/40');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/OLD/40;D/OLD/41;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L2;H9>H9;|L1/B/NEW;L1/D/NEW;|8');
        Observer.Verify();
    end;

    local procedure Txt1_WS_NK_MOVEOLD(var Host: TestPage "LT PRH WS NK"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_WS_NK_MOVEOLD(var Host: TestPage "LT PRH WS NK") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_WS_NK_MOVEOLD(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_WS_NK_MOVEOLD(var Host: TestPage "LT PRH WS NK"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_WS_NK_MOVEOLD(var Host: TestPage "LT PRH WS NK") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_WS_NK_MOVEOLD(Host) + ';';
            until not Host.P2.Next();
    end;

    [Test]
    procedure WS_NK_MOVE()
    var
        Host: TestPage "LT PRH WS NK";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOVE');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_WS_NK_MOVE(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_WS_NK_MOVE(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_WS_NK_MOVE(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_WS_NK_MOVE(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/OLD/40');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/40;D/OLD/41;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/OLD/40');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/OLD/40;D/OLD/41;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L2;H9>H9;||8');
        Observer.Verify();
    end;

    local procedure Txt1_WS_NK_MOVE(var Host: TestPage "LT PRH WS NK"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_WS_NK_MOVE(var Host: TestPage "LT PRH WS NK") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_WS_NK_MOVE(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_WS_NK_MOVE(var Host: TestPage "LT PRH WS NK"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_WS_NK_MOVE(var Host: TestPage "LT PRH WS NK") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_WS_NK_MOVE(Host) + ';';
            until not Host.P2.Next();
    end;

    [Test]
    procedure WS_NKT_LALL()
    var
        Host: TestPage "LT PRH WS NKT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('LALL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_WS_NKT_LALL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_WS_NKT_LALL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_WS_NKT_LALL(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_WS_NKT_LALL(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;');
        Observer.Expect('p1', 'B/NEW/30');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/30;D/NEW/31;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/TWO/32');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/TWO/32;D/TWO/33;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|L1/B/NEW;L1/D/NEW;|8');
        Observer.Verify();
    end;

    local procedure Txt1_WS_NKT_LALL(var Host: TestPage "LT PRH WS NKT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_WS_NKT_LALL(var Host: TestPage "LT PRH WS NKT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_WS_NKT_LALL(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_WS_NKT_LALL(var Host: TestPage "LT PRH WS NKT"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_WS_NKT_LALL(var Host: TestPage "LT PRH WS NKT") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_WS_NKT_LALL(Host) + ';';
            until not Host.P2.Next();
    end;

    [Test]
    procedure WS_NKT_MOVENEW()
    var
        Host: TestPage "LT PRH WS NKT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOVENEW');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_WS_NKT_MOVENEW(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_WS_NKT_MOVENEW(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_WS_NKT_MOVENEW(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_WS_NKT_MOVENEW(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/NEW/40');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/40;D/NEW/41;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/TWO/42');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/TWO/42;D/TWO/43;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L2;H9>H9;|L2/B/NEW;L2/D/NEW;|8');
        Observer.Verify();
    end;

    local procedure Txt1_WS_NKT_MOVENEW(var Host: TestPage "LT PRH WS NKT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_WS_NKT_MOVENEW(var Host: TestPage "LT PRH WS NKT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_WS_NKT_MOVENEW(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_WS_NKT_MOVENEW(var Host: TestPage "LT PRH WS NKT"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_WS_NKT_MOVENEW(var Host: TestPage "LT PRH WS NKT") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_WS_NKT_MOVENEW(Host) + ';';
            until not Host.P2.Next();
    end;
}

codeunit 86072 "LT PRH Relinked Document"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Head: Record "LT PRH Head";
        Line: Record "LT PRH Line";
        LineB: Record "LT PRH Line B";
        No: Code[20];
        Qty: Integer;
    begin
        LineB.DeleteAll();
        Line.DeleteAll();
        Head.DeleteAll();
        AddHead('H1', 'H1');
        AddHead('H2', 'L1');
        AddHead('H9', 'H9');
        foreach No in Numbers() do begin
            Line."Head No." := No;
            LineB."Head No." := No;
            Line."Group Code" := 'OLD';
            LineB."Group Code" := 'TWO';
            Qty += 10;
            Line.Book := 'B';
            Line.Qty := Qty;
            Line.Insert();
            Line.Book := 'D';
            Line.Qty := Qty + 1;
            Line.Insert();
            LineB.Book := 'B';
            LineB.Qty := Qty + 2;
            LineB.Insert();
            LineB.Book := 'D';
            LineB.Qty := Qty + 3;
            LineB.Insert();
            if false then begin
                Line.Book := 'F';
                Line.Qty := Qty + 4;
                Line.Insert();
                LineB.Book := 'F';
                LineB.Qty := Qty + 5;
                LineB.Insert();
            end;
        end;
        Commit();
        Log.Reset();
    end;

    local procedure Numbers() Result: List of [Code[20]]
    begin
        Result.Add('H2');
        Result.Add('H9');
        Result.Add('L1');
        Result.Add('L2');
    end;

    local procedure AddHead(No: Code[20]; LinkNo: Code[20])
    var
        Head: Record "LT PRH Head";
    begin
        Head."No." := No;
        Head."Link No." := LinkNo;
        Head.Insert();
    end;

    local procedure Stored() Result: Text
    var
        Head: Record "LT PRH Head";
        Line: Record "LT PRH Line";
    begin
        if Head.FindSet() then
            repeat
                Result += Head."No." + '>' + Head."Link No." + ';';
            until Head.Next() = 0;
        Result += '|';
        if Line.FindSet() then
            repeat
                if Line."Group Code" <> 'OLD' then
                    Result += Line."Head No." + '/' + Line.Book + '/' + Line."Group Code" + ';';
            until Line.Next() = 0;
        Result += '|' + Format(Line.Count());
    end;

    [Test]
    procedure Doc_NK_LALL()
    var
        Host: TestPage "LT PRH Doc NK";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('LALL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_NK_LALL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_NK_LALL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_Doc_NK_LALL(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_Doc_NK_LALL(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/NEW/30');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/30;D/NEW/31;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/NEW/30');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/NEW/30;D/NEW/31;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|L1/B/NEW;L1/D/NEW;|8');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_NK_LALL(var Host: TestPage "LT PRH Doc NK"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_NK_LALL(var Host: TestPage "LT PRH Doc NK") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_NK_LALL(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_Doc_NK_LALL(var Host: TestPage "LT PRH Doc NK"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_Doc_NK_LALL(var Host: TestPage "LT PRH Doc NK") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_Doc_NK_LALL(Host) + ';';
            until not Host.P2.Next();
    end;

    [Test]
    procedure Doc_NK_MOVENEW()
    var
        Host: TestPage "LT PRH Doc NK";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOVENEW');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_NK_MOVENEW(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_NK_MOVENEW(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_Doc_NK_MOVENEW(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_Doc_NK_MOVENEW(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/NEW/40');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/40;D/NEW/41;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/NEW/40');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/NEW/40;D/NEW/41;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L2;H9>H9;|L2/B/NEW;L2/D/NEW;|8');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_NK_MOVENEW(var Host: TestPage "LT PRH Doc NK"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_NK_MOVENEW(var Host: TestPage "LT PRH Doc NK") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_NK_MOVENEW(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_Doc_NK_MOVENEW(var Host: TestPage "LT PRH Doc NK"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_Doc_NK_MOVENEW(var Host: TestPage "LT PRH Doc NK") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_Doc_NK_MOVENEW(Host) + ';';
            until not Host.P2.Next();
    end;

    [Test]
    procedure Doc_NK_MOVEOLD()
    var
        Host: TestPage "LT PRH Doc NK";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOVEOLD');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_NK_MOVEOLD(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_NK_MOVEOLD(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_Doc_NK_MOVEOLD(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_Doc_NK_MOVEOLD(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/OLD/40');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/40;D/OLD/41;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/OLD/40');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/OLD/40;D/OLD/41;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L2;H9>H9;|L1/B/NEW;L1/D/NEW;|8');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_NK_MOVEOLD(var Host: TestPage "LT PRH Doc NK"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_NK_MOVEOLD(var Host: TestPage "LT PRH Doc NK") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_NK_MOVEOLD(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_Doc_NK_MOVEOLD(var Host: TestPage "LT PRH Doc NK"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_Doc_NK_MOVEOLD(var Host: TestPage "LT PRH Doc NK") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_Doc_NK_MOVEOLD(Host) + ';';
            until not Host.P2.Next();
    end;

    [Test]
    procedure Doc_NK_MOVE()
    var
        Host: TestPage "LT PRH Doc NK";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOVE');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_NK_MOVE(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_NK_MOVE(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_Doc_NK_MOVE(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_Doc_NK_MOVE(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/OLD/40');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/OLD/40;D/OLD/41;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/OLD/40');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/OLD/40;D/OLD/41;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L2;H9>H9;||8');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_NK_MOVE(var Host: TestPage "LT PRH Doc NK"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_NK_MOVE(var Host: TestPage "LT PRH Doc NK") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_NK_MOVE(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_Doc_NK_MOVE(var Host: TestPage "LT PRH Doc NK"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_Doc_NK_MOVE(var Host: TestPage "LT PRH Doc NK") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_Doc_NK_MOVE(Host) + ';';
            until not Host.P2.Next();
    end;

    [Test]
    procedure Doc_NKT_LALL()
    var
        Host: TestPage "LT PRH Doc NKT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('LALL');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_NKT_LALL(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_NKT_LALL(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_Doc_NKT_LALL(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_Doc_NKT_LALL(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;');
        Observer.Expect('p1', 'B/NEW/30');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/30;D/NEW/31;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/TWO/32');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/TWO/32;D/TWO/33;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L1;H9>H9;|L1/B/NEW;L1/D/NEW;|8');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_NKT_LALL(var Host: TestPage "LT PRH Doc NKT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_NKT_LALL(var Host: TestPage "LT PRH Doc NKT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_NKT_LALL(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_Doc_NKT_LALL(var Host: TestPage "LT PRH Doc NKT"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_Doc_NKT_LALL(var Host: TestPage "LT PRH Doc NKT") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_Doc_NKT_LALL(Host) + ';';
            until not Host.P2.Next();
    end;

    [Test]
    procedure Doc_NKT_MOVENEW()
    var
        Host: TestPage "LT PRH Doc NKT";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host.Op.SetValue('MOVENEW');
        Observer.Observe('set log', Log.Take());
        Observer.Observe('p1', Txt1_Doc_NKT_MOVENEW(Host));
        Observer.Observe('p1 log', Log.Take());
        Observer.Observe('p1 rows', Rows1_Doc_NKT_MOVENEW(Host));
        Observer.Observe('p1 rlog', Log.Take());
        Observer.Observe('p2', Txt2_Doc_NKT_MOVENEW(Host));
        Observer.Observe('p2 log', Log.Take());
        Observer.Observe('p2 rows', Rows2_Doc_NKT_MOVENEW(Host));
        Observer.Observe('p2 rlog', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;c1 ;c1 ;c1 ;c2 ;c2 ;c2 ;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('set log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('p1', 'B/NEW/40');
        Observer.Expect('p1 log', '');
        Observer.Expect('p1 rows', 'B/NEW/40;D/NEW/41;//0;');
        Observer.Expect('p1 rlog', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('p2', 'B/TWO/42');
        Observer.Expect('p2 log', '');
        Observer.Expect('p2 rows', 'B/TWO/42;D/TWO/43;//0;');
        Observer.Expect('p2 rlog', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('stored', 'H1>H1;H2>L2;H9>H9;|L2/B/NEW;L2/D/NEW;|8');
        Observer.Verify();
    end;

    local procedure Txt1_Doc_NKT_MOVENEW(var Host: TestPage "LT PRH Doc NKT"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_Doc_NKT_MOVENEW(var Host: TestPage "LT PRH Doc NKT") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_Doc_NKT_MOVENEW(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Txt2_Doc_NKT_MOVENEW(var Host: TestPage "LT PRH Doc NKT"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_Doc_NKT_MOVENEW(var Host: TestPage "LT PRH Doc NKT") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_Doc_NKT_MOVENEW(Host) + ';';
            until not Host.P2.Next();
    end;
}
