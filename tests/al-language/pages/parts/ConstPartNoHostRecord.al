// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables, pages, page extensions and codeunits (LT CNH).
// Probe (al-runner issue 11290, reported by FBakkensen; review of its fix): a part linked by const(..) on a Card or
//   Document host that stands on no record, beyond the rows and Editable() that PartUnderGroupRowState.al reads.
//   Readings: a row is Head/No./Qty/Kind; "tbl" is the whole line table. Test names: question, host (K Card,
//   D Document), part (L ListPart, C CardPart), link (1 one const, 2 two consts, M const and filter).
// What BC does (BC 28.5): on the host with no record the link is not applied to the part.
//   - Filter.GetFilter is empty, and a row the part inserts gets no const value (on a host with a record it does).
//   - A ListPart shows no row and reaches none; SetValue without New() inserts a row with no const value. A CardPart shows none at the open, but Next() and GoToKey reach any
//     line, also one the link excludes; SetValue after Next() changes that line. SetValue on it before that raises.
//   - OnOpenPage, OnNewRecord, OnAfterGetCurrRecord, OnQueryClosePage and OnClosePage run with a blank Rec;
//     OnFindRecord, OnNextRecord and OnAfterGetRecord do not run.
//   - A matching line inserted after the open is not shown by First(), also after CurrPage.Update(false).
// BC versions: 27, 28, 29

table 72626 "LT CNH Head"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 72627 "LT CNH Line"
{
    fields
    {
        field(1; Head; Code[10]) { }
        field(2; "No."; Code[10]) { }
        field(3; Qty; Decimal) { }
        field(4; Kind; Code[10]) { }
    }
    keys { key(PK; Head, "No.") { Clustered = true; } }
}

codeunit 72628 "LT CNH Log"
{
    SingleInstance = true;

    var
        T: Text;

    procedure Add(S: Text)
    begin
        T += S + ';';
    end;

    procedure Take() R: Text
    begin
        R := T;
        T := '';
    end;
}

codeunit 72629 "LT CNH Data"
{
    procedure Init(WithHead: Boolean; WithLine: Boolean)
    var
        Line: Record "LT CNH Line";
        Head: Record "LT CNH Head";
        Log: Codeunit "LT CNH Log";
    begin
        Line.DeleteAll();
        Head.DeleteAll();
        if WithHead then begin
            Head."No." := 'H1';
            Head.Insert();
        end;
        if WithLine then
            Ins('L1', 8);
        Log.Take();
    end;

    procedure Ins(No: Code[10]; Qty: Decimal)
    var
        Line: Record "LT CNH Line";
    begin
        Line.Head := 'H1';
        Line."No." := No;
        Line.Qty := Qty;
        Line.Kind := 'K';
        Line.Insert();
    end;

    procedure Other()
    var
        Line: Record "LT CNH Line";
    begin
        Line.Head := 'H2';
        Line."No." := 'M1';
        Line.Qty := 4;
        Line.Kind := 'X';
        Line.Insert();
    end;

    procedure Dump() R: Text
    var
        Line: Record "LT CNH Line";
    begin
        if Line.FindSet() then
            repeat
                R += StrSubstNo('%1/%2/%3/%4,', Line.Head, Line."No.", Line.Qty, Line.Kind);
            until Line.Next() = 0;
    end;
}

page 72630 "LT CNH PL Plain"
{
    ApplicationArea = All;
    PageType = ListPart;
    SourceTable = "LT CNH Line";

    layout
    {
        area(Content)
        {
            repeater(Rep)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }


    var
        Log: Codeunit "LT CNH Log";
}

page 72631 "LT CNH KL1 Plain"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PL Plain")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(HIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }
}

page 72632 "LT CNH PC Plain"
{
    ApplicationArea = All;
    PageType = CardPart;
    SourceTable = "LT CNH Line";

    layout
    {
        area(Content)
        {
            group(Rep)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }


    var
        Log: Codeunit "LT CNH Log";
}

page 72633 "LT CNH KC1 Plain"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PC Plain")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(HIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }
}

page 72634 "LT CNH DC1 Plain"
{
    ApplicationArea = All;
    PageType = Document;
    SourceTable = "LT CNH Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PC Plain")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(HIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }
}

page 72635 "LT CNH PL Open"
{
    ApplicationArea = All;
    PageType = ListPart;
    SourceTable = "LT CNH Line";

    layout
    {
        area(Content)
        {
            repeater(Rep)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('Open ' + StrSubstNo('%1/%2/%3', Rec.Head, Rec."No.", Rec.Qty));
    end;

    var
        Log: Codeunit "LT CNH Log";
}

page 72636 "LT CNH KL1 Open"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PL Open")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(HIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }
}

page 72637 "LT CNH PL Find"
{
    ApplicationArea = All;
    PageType = ListPart;
    SourceTable = "LT CNH Line";

    layout
    {
        area(Content)
        {
            repeater(Rep)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Ok: Boolean;
    begin
        Log.Add('Find ' + StrSubstNo('%1/%2/%3', Rec.Head, Rec."No.", Rec.Qty));
        Ok := Rec.Find(Which);
        Log.Add('found ' + Which + ' ' + Format(Ok) + ' ' + StrSubstNo('%1/%2/%3', Rec.Head, Rec."No.", Rec.Qty));
        exit(Ok);
    end;

    var
        Log: Codeunit "LT CNH Log";
}

page 72638 "LT CNH KL1 Find"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PL Find")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(HIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }
}

page 72639 "LT CNH PL NextR"
{
    ApplicationArea = All;
    PageType = ListPart;
    SourceTable = "LT CNH Line";

    layout
    {
        area(Content)
        {
            repeater(Rep)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNextRecord(Steps: Integer): Integer
    var
        N: Integer;
    begin
        Log.Add('NextR ' + StrSubstNo('%1/%2/%3', Rec.Head, Rec."No.", Rec.Qty));
        N := Rec.Next(Steps);
        Log.Add('stepped ' + Format(Steps) + ' ' + Format(N) + ' ' + StrSubstNo('%1/%2/%3', Rec.Head, Rec."No.", Rec.Qty));
        exit(N);
    end;

    var
        Log: Codeunit "LT CNH Log";
}

page 72640 "LT CNH KL1 NextR"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PL NextR")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(HIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }
}

page 72641 "LT CNH PL New"
{
    ApplicationArea = All;
    PageType = ListPart;
    SourceTable = "LT CNH Line";

    layout
    {
        area(Content)
        {
            repeater(Rep)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('New ' + StrSubstNo('%1/%2/%3', Rec.Head, Rec."No.", Rec.Qty));
    end;

    var
        Log: Codeunit "LT CNH Log";
}

page 72642 "LT CNH KL1 New"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PL New")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(HIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }
}

page 72643 "LT CNH PL Get"
{
    ApplicationArea = All;
    PageType = ListPart;
    SourceTable = "LT CNH Line";

    layout
    {
        area(Content)
        {
            repeater(Rep)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('Get ' + StrSubstNo('%1/%2/%3', Rec.Head, Rec."No.", Rec.Qty));
    end;

    var
        Log: Codeunit "LT CNH Log";
}

page 72644 "LT CNH KL1 Get"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PL Get")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(HIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }
}

page 72645 "LT CNH PL Curr"
{
    ApplicationArea = All;
    PageType = ListPart;
    SourceTable = "LT CNH Line";

    layout
    {
        area(Content)
        {
            repeater(Rep)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('Curr ' + StrSubstNo('%1/%2/%3', Rec.Head, Rec."No.", Rec.Qty));
    end;

    var
        Log: Codeunit "LT CNH Log";
}

page 72646 "LT CNH KL1 Curr"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PL Curr")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(HIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }
}

page 72647 "LT CNH PL QClose"
{
    ApplicationArea = All;
    PageType = ListPart;
    SourceTable = "LT CNH Line";

    layout
    {
        area(Content)
        {
            repeater(Rep)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('QClose ' + StrSubstNo('%1/%2/%3', Rec.Head, Rec."No.", Rec.Qty));
        exit(true);
    end;

    var
        Log: Codeunit "LT CNH Log";
}

page 72648 "LT CNH KL1 QClose"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PL QClose")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(HIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }
}

page 72649 "LT CNH PL Close"
{
    ApplicationArea = All;
    PageType = ListPart;
    SourceTable = "LT CNH Line";

    layout
    {
        area(Content)
        {
            repeater(Rep)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnClosePage()
    begin
        Log.Add('Close ' + StrSubstNo('%1/%2/%3', Rec.Head, Rec."No.", Rec.Qty));
    end;

    var
        Log: Codeunit "LT CNH Log";
}

page 72650 "LT CNH KL1 Close"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PL Close")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(HIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }
}

page 72651 "LT CNH PL XCurr"
{
    ApplicationArea = All;
    PageType = ListPart;
    SourceTable = "LT CNH Line";

    layout
    {
        area(Content)
        {
            repeater(Rep)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }


    var
        Log: Codeunit "LT CNH Log";
}

page 72652 "LT CNH KL1 XCurr"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PL XCurr")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(HIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }
}

page 72653 "LT CNH PL SCurr"
{
    ApplicationArea = All;
    PageType = ListPart;
    SourceTable = "LT CNH Line";

    layout
    {
        area(Content)
        {
            repeater(Rep)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }


    var
        Log: Codeunit "LT CNH Log";
}

page 72654 "LT CNH KL1 SCurr"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PL SCurr")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(HIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }
}

page 72655 "LT CNH PL XGet"
{
    ApplicationArea = All;
    PageType = ListPart;
    SourceTable = "LT CNH Line";

    layout
    {
        area(Content)
        {
            repeater(Rep)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }


    var
        Log: Codeunit "LT CNH Log";
}

page 72656 "LT CNH KL1 XGet"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PL XGet")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(HIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }
}

page 72657 "LT CNH PL SGet"
{
    ApplicationArea = All;
    PageType = ListPart;
    SourceTable = "LT CNH Line";

    layout
    {
        area(Content)
        {
            repeater(Rep)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }


    var
        Log: Codeunit "LT CNH Log";
}

page 72658 "LT CNH KL1 SGet"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PL SGet")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(HIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }
}

page 72659 "LT CNH PC Curr"
{
    ApplicationArea = All;
    PageType = CardPart;
    SourceTable = "LT CNH Line";

    layout
    {
        area(Content)
        {
            group(Rep)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('Curr ' + StrSubstNo('%1/%2/%3', Rec.Head, Rec."No.", Rec.Qty));
    end;

    var
        Log: Codeunit "LT CNH Log";
}

page 72660 "LT CNH DC1 Curr"
{
    ApplicationArea = All;
    PageType = Document;
    SourceTable = "LT CNH Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PC Curr")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(HIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }
}

page 72661 "LT CNH PC New"
{
    ApplicationArea = All;
    PageType = CardPart;
    SourceTable = "LT CNH Line";

    layout
    {
        area(Content)
        {
            group(Rep)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('New ' + StrSubstNo('%1/%2/%3', Rec.Head, Rec."No.", Rec.Qty));
    end;

    var
        Log: Codeunit "LT CNH Log";
}

page 72662 "LT CNH KC1 New"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PC New")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(HIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }
}

page 72663 "LT CNH DL1 Plain"
{
    ApplicationArea = All;
    PageType = Document;
    SourceTable = "LT CNH Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PL Plain")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(HIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }
}

page 72664 "LT CNH KLM Plain"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PL Plain")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1'), Kind = filter('K');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(HIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }
}

page 72665 "LT CNH KL2 Plain"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PL Plain")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1'), Kind = const('K');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(HIns)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Data: Codeunit "LT CNH Data";
                begin
                    Data.Ins('L9', 3);
                end;
            }
        }
    }
}

pageextension 72666 "LT CNH EL XCurr" extends "LT CNH PL XCurr"
{
    trigger OnAfterGetCurrRecord()
    begin
        ELog.Add('Curr ' + StrSubstNo('%1/%2/%3', Rec.Head, Rec."No.", Rec.Qty));
    end;

    var
        ELog: Codeunit "LT CNH Log";
}

pageextension 72667 "LT CNH EL XGet" extends "LT CNH PL XGet"
{
    trigger OnAfterGetRecord()
    begin
        ELog.Add('Get ' + StrSubstNo('%1/%2/%3', Rec.Head, Rec."No.", Rec.Qty));
    end;

    var
        ELog: Codeunit "LT CNH Log";
}

codeunit 72668 "LT CNH Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"LT CNH PL SCurr", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure OnLSCurr(var Rec: Record "LT CNH Line")
    var
        Log: Codeunit "LT CNH Log";
    begin
        Log.Add('Curr ' + StrSubstNo('%1/%2/%3', Rec.Head, Rec."No.", Rec.Qty));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT CNH PL SGet", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure OnLSGet(var Rec: Record "LT CNH Line")
    var
        Log: Codeunit "LT CNH Log";
    begin
        Log.Add('Get ' + StrSubstNo('%1/%2/%3', Rec.Head, Rec."No.", Rec.Qty));
    end;
}

codeunit 72669 "LT CNH Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Q1_KL1_Qty_Ln_Dir_B()
    var
        TP: TestPage "LT CNH KL1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        TP.Cst.Qty.SetValue(5);
        S := 'set tbl=' + Data.Dump();
        S += ' rd[raw ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' N=' + Format(TP.Cst.Next()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value) + ']';
        S += ' tbl=' + Data.Dump();

        Observer.Observe('r', S);
        Observer.Expect('r', 'set tbl=//0/,H1/L1/8/K, rd[raw //5.00/ F=Yes //5.00/ N=Yes //0.00/] tbl=//5/,H1/L1/8/K,');
        Observer.Verify();
    end;

    [Test]
    procedure Q1_KL1_Head_Ln_Dir_C()
    var
        TP: TestPage "LT CNH KL1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        TP.Cst.Head.SetValue('H2');
        S := 'set tbl=' + Data.Dump();
        TP.Close();
        S += ' closed tbl=' + Data.Dump();

        Observer.Observe('r', S);
        Observer.Expect('r', 'set tbl=H1/L1/8/K, closed tbl=H1/L1/8/K,H2//0/,');
        Observer.Verify();
    end;

    [Test]
    procedure Q1_KC1_Qty_Ln_Dir_A()
    var
        TP: TestPage "LT CNH KC1 Plain";
        Data: Codeunit "LT CNH Data";
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        asserterror TP.Cst.Qty.SetValue(5);
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('error', 'The row does not exist on the TestPage.');
        Observer.Verify();
    end;

    [Test]
    procedure Q1_KL1_Qty_Ln_New_C()
    var
        TP: TestPage "LT CNH KL1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        TP.Cst.New();
        TP.Cst.Qty.SetValue(5);
        S := 'set tbl=' + Data.Dump();
        TP.Close();
        S += ' closed tbl=' + Data.Dump();

        Observer.Observe('r', S);
        Observer.Expect('r', 'set tbl=H1/L1/8/K, closed tbl=//5/,H1/L1/8/K,');
        Observer.Verify();
    end;

    [Test]
    procedure Q1_KC1_Qty_Ln_New_C()
    var
        TP: TestPage "LT CNH KC1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        TP.Cst.New();
        TP.Cst.Qty.SetValue(5);
        S := 'set tbl=' + Data.Dump();
        TP.Close();
        S += ' closed tbl=' + Data.Dump();

        Observer.Observe('r', S);
        Observer.Expect('r', 'set tbl=//0/,H1/L1/8/K, closed tbl=//5/,H1/L1/8/K,');
        Observer.Verify();
    end;

    [Test]
    procedure Q1_DC1_No_Ln_New_C()
    var
        TP: TestPage "LT CNH DC1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        TP.Cst.New();
        TP.Cst."No.".SetValue('N9');
        S := 'set tbl=' + Data.Dump();
        TP.Close();
        S += ' closed tbl=' + Data.Dump();

        Observer.Observe('r', S);
        Observer.Expect('r', 'set tbl=H1/L1/8/K, closed tbl=/N9/0/,H1/L1/8/K,');
        Observer.Verify();
    end;

    [Test]
    procedure E2_KL1_Qty_New_C()
    var
        TP: TestPage "LT CNH KL1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(true, true);
        TP.OpenEdit();
        TP.Cst.New();
        TP.Cst.Qty.SetValue(5);
        S := 'set tbl=' + Data.Dump();
        TP.Close();
        S += ' closed tbl=' + Data.Dump();

        Observer.Observe('r', S);
        Observer.Expect('r', 'set tbl=H1/L1/8/K, closed tbl=H1//5/,H1/L1/8/K,');
        Observer.Verify();
    end;

    [Test]
    procedure E2_KC1_Qty_Dir_C()
    var
        TP: TestPage "LT CNH KC1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(true, true);
        TP.OpenEdit();
        TP.Cst.Qty.SetValue(5);
        S := 'set tbl=' + Data.Dump();
        TP.Close();
        S += ' closed tbl=' + Data.Dump();

        Observer.Observe('r', S);
        Observer.Expect('r', 'set tbl=H1/L1/8/K, closed tbl=H1/L1/5/K,');
        Observer.Verify();
    end;

    [Test]
    procedure Q2_KL1_Open_Edit()
    var
        TP: TestPage "LT CNH KL1 Open";
        Data: Codeunit "LT CNH Data";
        Log: Codeunit "LT CNH Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        S := 'open=[' + Log.Take() + ']';
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' first=[' + Log.Take() + ']';
        TP.Close();
        S += ' close=[' + Log.Take() + ']';

        Observer.Observe('r', S);
        Observer.Expect('r', 'open=[Open //0;] F=No //0.00/ first=[] close=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Q2_KL1_Find_Edit()
    var
        TP: TestPage "LT CNH KL1 Find";
        Data: Codeunit "LT CNH Data";
        Log: Codeunit "LT CNH Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        S := 'open=[' + Log.Take() + ']';
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' first=[' + Log.Take() + ']';
        TP.Close();
        S += ' close=[' + Log.Take() + ']';

        Observer.Observe('r', S);
        Observer.Expect('r', 'open=[] F=No //0.00/ first=[] close=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Q2_KL1_NextR_Edit()
    var
        TP: TestPage "LT CNH KL1 NextR";
        Data: Codeunit "LT CNH Data";
        Log: Codeunit "LT CNH Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        S := 'open=[' + Log.Take() + ']';
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' first=[' + Log.Take() + ']';
        TP.Close();
        S += ' close=[' + Log.Take() + ']';

        Observer.Observe('r', S);
        Observer.Expect('r', 'open=[] F=No //0.00/ first=[] close=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Q2_KL1_New_Edit()
    var
        TP: TestPage "LT CNH KL1 New";
        Data: Codeunit "LT CNH Data";
        Log: Codeunit "LT CNH Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        S := 'open=[' + Log.Take() + ']';
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' first=[' + Log.Take() + ']';
        TP.Close();
        S += ' close=[' + Log.Take() + ']';

        Observer.Observe('r', S);
        Observer.Expect('r', 'open=[New //0;New //0;New //0;] F=No //0.00/ first=[] close=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Q2_KL1_Get_Edit()
    var
        TP: TestPage "LT CNH KL1 Get";
        Data: Codeunit "LT CNH Data";
        Log: Codeunit "LT CNH Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        S := 'open=[' + Log.Take() + ']';
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' first=[' + Log.Take() + ']';
        TP.Close();
        S += ' close=[' + Log.Take() + ']';

        Observer.Observe('r', S);
        Observer.Expect('r', 'open=[] F=No //0.00/ first=[] close=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Q2_KL1_Curr_Edit()
    var
        TP: TestPage "LT CNH KL1 Curr";
        Data: Codeunit "LT CNH Data";
        Log: Codeunit "LT CNH Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        S := 'open=[' + Log.Take() + ']';
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' first=[' + Log.Take() + ']';
        TP.Close();
        S += ' close=[' + Log.Take() + ']';

        Observer.Observe('r', S);
        Observer.Expect('r', 'open=[Curr //0;Curr //0;Curr //0;] F=No //0.00/ first=[] close=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Q2_KL1_QClose_Edit()
    var
        TP: TestPage "LT CNH KL1 QClose";
        Data: Codeunit "LT CNH Data";
        Log: Codeunit "LT CNH Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        S := 'open=[' + Log.Take() + ']';
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' first=[' + Log.Take() + ']';
        TP.Close();
        S += ' close=[' + Log.Take() + ']';

        Observer.Observe('r', S);
        Observer.Expect('r', 'open=[] F=No //0.00/ first=[] close=[QClose //0;]');
        Observer.Verify();
    end;

    [Test]
    procedure Q2_KL1_Close_Edit()
    var
        TP: TestPage "LT CNH KL1 Close";
        Data: Codeunit "LT CNH Data";
        Log: Codeunit "LT CNH Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        S := 'open=[' + Log.Take() + ']';
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' first=[' + Log.Take() + ']';
        TP.Close();
        S += ' close=[' + Log.Take() + ']';

        Observer.Observe('r', S);
        Observer.Expect('r', 'open=[] F=No //0.00/ first=[] close=[Close //0;]');
        Observer.Verify();
    end;

    [Test]
    procedure Q2_KL1_XCurr_Edit()
    var
        TP: TestPage "LT CNH KL1 XCurr";
        Data: Codeunit "LT CNH Data";
        Log: Codeunit "LT CNH Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        S := 'open=[' + Log.Take() + ']';
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' first=[' + Log.Take() + ']';
        TP.Close();
        S += ' close=[' + Log.Take() + ']';

        Observer.Observe('r', S);
        Observer.Expect('r', 'open=[Curr //0;Curr //0;Curr //0;] F=No //0.00/ first=[] close=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Q2_KL1_SCurr_Edit()
    var
        TP: TestPage "LT CNH KL1 SCurr";
        Data: Codeunit "LT CNH Data";
        Log: Codeunit "LT CNH Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        S := 'open=[' + Log.Take() + ']';
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' first=[' + Log.Take() + ']';
        TP.Close();
        S += ' close=[' + Log.Take() + ']';

        Observer.Observe('r', S);
        Observer.Expect('r', 'open=[Curr //0;Curr //0;Curr //0;] F=No //0.00/ first=[] close=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Q2_KL1_XGet_Edit()
    var
        TP: TestPage "LT CNH KL1 XGet";
        Data: Codeunit "LT CNH Data";
        Log: Codeunit "LT CNH Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        S := 'open=[' + Log.Take() + ']';
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' first=[' + Log.Take() + ']';
        TP.Close();
        S += ' close=[' + Log.Take() + ']';

        Observer.Observe('r', S);
        Observer.Expect('r', 'open=[] F=No //0.00/ first=[] close=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Q2_KL1_SGet_Edit()
    var
        TP: TestPage "LT CNH KL1 SGet";
        Data: Codeunit "LT CNH Data";
        Log: Codeunit "LT CNH Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        S := 'open=[' + Log.Take() + ']';
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' first=[' + Log.Take() + ']';
        TP.Close();
        S += ' close=[' + Log.Take() + ']';

        Observer.Observe('r', S);
        Observer.Expect('r', 'open=[] F=No //0.00/ first=[] close=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Q2_KL1_Curr_View()
    var
        TP: TestPage "LT CNH KL1 Curr";
        Data: Codeunit "LT CNH Data";
        Log: Codeunit "LT CNH Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenView();
        S := 'open=[' + Log.Take() + ']';
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' first=[' + Log.Take() + ']';
        TP.Close();
        S += ' close=[' + Log.Take() + ']';

        Observer.Observe('r', S);
        Observer.Expect('r', 'open=[Curr //0;] F=No /// first=[] close=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Q2_DC1_Curr_Edit()
    var
        TP: TestPage "LT CNH DC1 Curr";
        Data: Codeunit "LT CNH Data";
        Log: Codeunit "LT CNH Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        S := 'open=[' + Log.Take() + ']';
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' first=[' + Log.Take() + ']';
        TP.Close();
        S += ' close=[' + Log.Take() + ']';

        Observer.Observe('r', S);
        Observer.Expect('r', 'open=[Curr //0;Curr //0;] F=No /// first=[Curr //0;Curr //0;] close=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Q2_KC1_New_Edit()
    var
        TP: TestPage "LT CNH KC1 New";
        Data: Codeunit "LT CNH Data";
        Log: Codeunit "LT CNH Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        S := 'open=[' + Log.Take() + ']';
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' first=[' + Log.Take() + ']';
        TP.Close();
        S += ' close=[' + Log.Take() + ']';

        Observer.Observe('r', S);
        Observer.Expect('r', 'open=[New //0;New //0;] F=No /// first=[New //0;New //0;] close=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Q3_KL1_Test_No_ReadUpd_Edit()
    var
        TP: TestPage "LT CNH KL1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, false);
        TP.OpenEdit();
        S := '';
        Data.Ins('L9', 3);
        S += ' before[raw ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' N=' + Format(TP.Cst.Next()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value) + ']';
        TP.Upd.Invoke();
        S += ' after[raw ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' N=' + Format(TP.Cst.Next()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value) + ']';
        S += ' tbl=' + Data.Dump();

        Observer.Observe('r', S);
        Observer.Expect('r', ' before[raw //0.00/ F=No //0.00/ N=No //0.00/] after[raw //0.00/ F=No //0.00/ N=No //0.00/] tbl=H1/L9/3/K,');
        Observer.Verify();
    end;

    [Test]
    procedure Q3_KC1_Part_No_Upd_Edit()
    var
        TP: TestPage "LT CNH KC1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, false);
        TP.OpenEdit();
        S := '';
        TP.Cst.PIns.Invoke();
        TP.Upd.Invoke();
        S += ' after[raw ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' N=' + Format(TP.Cst.Next()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value) + ']';
        S += ' tbl=' + Data.Dump();

        Observer.Observe('r', S);
        Observer.Expect('r', ' after[raw /// F=No /// N=Yes H1/L9/3.00/K] tbl=H1/L9/3/K,');
        Observer.Verify();
    end;

    [Test]
    procedure Q3_DL1_Host_No_ReadUpd_Edit()
    var
        TP: TestPage "LT CNH DL1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, false);
        TP.OpenEdit();
        S := '';
        TP.HIns.Invoke();
        S += ' before[raw ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' N=' + Format(TP.Cst.Next()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value) + ']';
        TP.Upd.Invoke();
        S += ' after[raw ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' N=' + Format(TP.Cst.Next()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value) + ']';
        S += ' tbl=' + Data.Dump();

        Observer.Observe('r', S);
        Observer.Expect('r', ' before[raw //0.00/ F=No //0.00/ N=No //0.00/] after[raw //0.00/ F=No //0.00/ N=No //0.00/] tbl=H1/L9/3/K,');
        Observer.Verify();
    end;

    [Test]
    procedure Q4_KC1_Edit_NoHd_Ln()
    var
        TP: TestPage "LT CNH KC1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        S := 'QtyEd,HeadEd,NoEd,QtyEn,HeadEn,NoEn,PartEd,PartEn=';
        S += Format(TP.Cst.Qty.Editable(), 0, 2);
        S += Format(TP.Cst.Head.Editable(), 0, 2);
        S += Format(TP.Cst."No.".Editable(), 0, 2);
        S += Format(TP.Cst.Qty.Enabled(), 0, 2);
        S += Format(TP.Cst.Head.Enabled(), 0, 2);
        S += Format(TP.Cst."No.".Enabled(), 0, 2);
        S += Format(TP.Cst.Editable(), 0, 2);
        S += Format(TP.Cst.Enabled(), 0, 2);
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        TP.Close();

        Observer.Observe('r', S);
        Observer.Expect('r', 'QtyEd,HeadEd,NoEd,QtyEn,HeadEn,NoEn,PartEd,PartEn=00011111 F=No ///');
        Observer.Verify();
    end;

    [Test]
    procedure Q4_KC1_View_NoHd_Ln()
    var
        TP: TestPage "LT CNH KC1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenView();
        S := 'QtyEd,HeadEd,NoEd,QtyEn,HeadEn,NoEn,PartEd,PartEn=';
        S += Format(TP.Cst.Qty.Editable(), 0, 2);
        S += Format(TP.Cst.Head.Editable(), 0, 2);
        S += Format(TP.Cst."No.".Editable(), 0, 2);
        S += Format(TP.Cst.Qty.Enabled(), 0, 2);
        S += Format(TP.Cst.Head.Enabled(), 0, 2);
        S += Format(TP.Cst."No.".Enabled(), 0, 2);
        S += Format(TP.Cst.Editable(), 0, 2);
        S += Format(TP.Cst.Enabled(), 0, 2);
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        TP.Close();

        Observer.Observe('r', S);
        Observer.Expect('r', 'QtyEd,HeadEd,NoEd,QtyEn,HeadEn,NoEn,PartEd,PartEn=00011101 F=No ///');
        Observer.Verify();
    end;

    [Test]
    procedure Q4_KC1_New_NoHd_Ln()
    var
        TP: TestPage "LT CNH KC1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenNew();
        S := 'QtyEd,HeadEd,NoEd,QtyEn,HeadEn,NoEn,PartEd,PartEn=';
        S += Format(TP.Cst.Qty.Editable(), 0, 2);
        S += Format(TP.Cst.Head.Editable(), 0, 2);
        S += Format(TP.Cst."No.".Editable(), 0, 2);
        S += Format(TP.Cst.Qty.Enabled(), 0, 2);
        S += Format(TP.Cst.Head.Enabled(), 0, 2);
        S += Format(TP.Cst."No.".Enabled(), 0, 2);
        S += Format(TP.Cst.Editable(), 0, 2);
        S += Format(TP.Cst.Enabled(), 0, 2);
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        TP.Close();

        Observer.Observe('r', S);
        Observer.Expect('r', 'QtyEd,HeadEd,NoEd,QtyEn,HeadEn,NoEn,PartEd,PartEn=11111111 F=Yes H1/L1/8.00/K');
        Observer.Verify();
    end;

    [Test]
    procedure Q4_KC1_Run_NoHd_Ln()
    var
        TP: TestPage "LT CNH KC1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.Trap();
        Page.Run(Page::"LT CNH KC1 Plain");
        S := 'QtyEd,HeadEd,NoEd,QtyEn,HeadEn,NoEn,PartEd,PartEn=';
        S += Format(TP.Cst.Qty.Editable(), 0, 2);
        S += Format(TP.Cst.Head.Editable(), 0, 2);
        S += Format(TP.Cst."No.".Editable(), 0, 2);
        S += Format(TP.Cst.Qty.Enabled(), 0, 2);
        S += Format(TP.Cst.Head.Enabled(), 0, 2);
        S += Format(TP.Cst."No.".Enabled(), 0, 2);
        S += Format(TP.Cst.Editable(), 0, 2);
        S += Format(TP.Cst.Enabled(), 0, 2);
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        TP.Close();

        Observer.Observe('r', S);
        Observer.Expect('r', 'QtyEd,HeadEd,NoEd,QtyEn,HeadEn,NoEn,PartEd,PartEn=00011111 F=No ///');
        Observer.Verify();
    end;

    [Test]
    procedure Q4_KL1_Run_NoHd_Ln()
    var
        TP: TestPage "LT CNH KL1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.Trap();
        Page.Run(Page::"LT CNH KL1 Plain");
        S := 'QtyEd,HeadEd,NoEd,QtyEn,HeadEn,NoEn,PartEd,PartEn=';
        S += Format(TP.Cst.Qty.Editable(), 0, 2);
        S += Format(TP.Cst.Head.Editable(), 0, 2);
        S += Format(TP.Cst."No.".Editable(), 0, 2);
        S += Format(TP.Cst.Qty.Enabled(), 0, 2);
        S += Format(TP.Cst.Head.Enabled(), 0, 2);
        S += Format(TP.Cst."No.".Enabled(), 0, 2);
        S += Format(TP.Cst.Editable(), 0, 2);
        S += Format(TP.Cst.Enabled(), 0, 2);
        S += ' F=' + Format(TP.Cst.First()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        TP.Close();

        Observer.Observe('r', S);
        Observer.Expect('r', 'QtyEd,HeadEd,NoEd,QtyEn,HeadEn,NoEn,PartEd,PartEn=11111111 F=No //0.00/');
        Observer.Verify();
    end;

    [Test]
    procedure Q5_KL1_Edit_NoHd_Ln()
    var
        TP: TestPage "LT CNH KL1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        S := '';
        S += 'open ' + StrSubstNo('Head=%1|No=%2|Qty=%3|Kind=%4', TP.Cst.Filter.GetFilter(Head), TP.Cst.Filter.GetFilter("No."), TP.Cst.Filter.GetFilter(Qty), TP.Cst.Filter.GetFilter(Kind));
        S += ' F=' + Format(TP.Cst.First());
        S += ' afterFirst ' + StrSubstNo('Head=%1|No=%2|Qty=%3|Kind=%4', TP.Cst.Filter.GetFilter(Head), TP.Cst.Filter.GetFilter("No."), TP.Cst.Filter.GetFilter(Qty), TP.Cst.Filter.GetFilter(Kind));

        Observer.Observe('r', S);
        Observer.Expect('r', 'open Head=|No=|Qty=|Kind= F=No afterFirst Head=|No=|Qty=|Kind=');
        Observer.Verify();
    end;

    [Test]
    procedure Q5_KLM_Edit_NoHd_Ln()
    var
        TP: TestPage "LT CNH KLM Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        S := '';
        S += 'open ' + StrSubstNo('Head=%1|No=%2|Qty=%3|Kind=%4', TP.Cst.Filter.GetFilter(Head), TP.Cst.Filter.GetFilter("No."), TP.Cst.Filter.GetFilter(Qty), TP.Cst.Filter.GetFilter(Kind));
        S += ' F=' + Format(TP.Cst.First());
        S += ' afterFirst ' + StrSubstNo('Head=%1|No=%2|Qty=%3|Kind=%4', TP.Cst.Filter.GetFilter(Head), TP.Cst.Filter.GetFilter("No."), TP.Cst.Filter.GetFilter(Qty), TP.Cst.Filter.GetFilter(Kind));

        Observer.Observe('r', S);
        Observer.Expect('r', 'open Head=|No=|Qty=|Kind= F=No afterFirst Head=|No=|Qty=|Kind=');
        Observer.Verify();
    end;

    [Test]
    procedure Q5_KL2_View_NoHd_Ln()
    var
        TP: TestPage "LT CNH KL2 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenView();
        S := '';
        S += 'open ' + StrSubstNo('Head=%1|No=%2|Qty=%3|Kind=%4', TP.Cst.Filter.GetFilter(Head), TP.Cst.Filter.GetFilter("No."), TP.Cst.Filter.GetFilter(Qty), TP.Cst.Filter.GetFilter(Kind));
        S += ' F=' + Format(TP.Cst.First());
        S += ' afterFirst ' + StrSubstNo('Head=%1|No=%2|Qty=%3|Kind=%4', TP.Cst.Filter.GetFilter(Head), TP.Cst.Filter.GetFilter("No."), TP.Cst.Filter.GetFilter(Qty), TP.Cst.Filter.GetFilter(Kind));

        Observer.Observe('r', S);
        Observer.Expect('r', 'open Head=|No=|Qty=|Kind= F=No afterFirst Head=|No=|Qty=|Kind=');
        Observer.Verify();
    end;

    [Test]
    procedure E1_KC1_Other_Edit_Next()
    var
        TP: TestPage "LT CNH KC1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, false);
        Data.Other();
        TP.OpenEdit();
        S := '';
        S += 'r=' + Format(TP.Cst.Next()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);

        Observer.Observe('r', S);
        Observer.Expect('r', 'r=Yes H2/M1/4.00/X');
        Observer.Verify();
    end;

    [Test]
    procedure E1_KC1_Ln_Edit_Key()
    var
        TP: TestPage "LT CNH KC1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        S := '';
        S += 'r=' + Format(TP.Cst.GoToKey('H1', 'L1')) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);

        Observer.Observe('r', S);
        Observer.Expect('r', 'r=Yes H1/L1/8.00/K');
        Observer.Verify();
    end;

    [Test]
    procedure E1_KL1_Other_Edit_Next()
    var
        TP: TestPage "LT CNH KL1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, false);
        Data.Other();
        TP.OpenEdit();
        S := '';
        S += 'r=' + Format(TP.Cst.Next()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);

        Observer.Observe('r', S);
        Observer.Expect('r', 'r=No //0.00/');
        Observer.Verify();
    end;

    [Test]
    procedure E1_KL1_Ln_Edit_Last()
    var
        TP: TestPage "LT CNH KL1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        S := '';
        S += 'r=' + Format(TP.Cst.Last()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);

        Observer.Observe('r', S);
        Observer.Expect('r', 'r=No //0.00/');
        Observer.Verify();
    end;

    [Test]
    procedure E3_KC1_Ln_NextSet()
    var
        TP: TestPage "LT CNH KC1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        S := 'N=' + Format(TP.Cst.Next()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        TP.Cst.Qty.SetValue(5);
        S += ' set tbl=' + Data.Dump();
        TP.Close();
        S += ' closed tbl=' + Data.Dump();

        Observer.Observe('r', S);
        Observer.Expect('r', 'N=Yes H1/L1/8.00/K set tbl=H1/L1/8/K, closed tbl=H1/L1/5/K,');
        Observer.Verify();
    end;

    [Test]
    procedure E3_KL1_Ln_NextSet()
    var
        TP: TestPage "LT CNH KL1 Plain";
        Data: Codeunit "LT CNH Data";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Data.Init(false, true);
        TP.OpenEdit();
        S := 'N=' + Format(TP.Cst.Next()) + ' ' + StrSubstNo('%1/%2/%3/%4', TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        TP.Cst.Qty.SetValue(5);
        S += ' set tbl=' + Data.Dump();
        TP.Close();
        S += ' closed tbl=' + Data.Dump();

        Observer.Observe('r', S);
        Observer.Expect('r', 'N=No //0.00/ set tbl=//0/,H1/L1/8/K, closed tbl=//5/,H1/L1/8/K,');
        Observer.Verify();
    end;
}
