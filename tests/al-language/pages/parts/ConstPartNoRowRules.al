// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); tables LT CNH Head and LT CNH Line and the pages "LT CNH KL1 Plain" (Card with a
//   const(..)-linked ListPart) and "LT CNH KC1 Plain" (the same with a CardPart) of ConstPartNoHostRecord.al; own pages
//   and subscribers (LT CNR).
// Probe (al-runner issue 11290, reported by FBakkensen; review of its fix): the rules for a part on a page that shows no
//   row. The host stands on no record unless a test says otherwise. Every value comes from BC 28.5. In a value, a row is
//   Head/No./Qty/Kind, "tbl" or "t" is the line table, {..} is the error text of a call used as a statement.
// Rules, one block of tests each:
//   R1  a temporary part filled by its own trigger, a page procedure or an event subscriber. The CardPart cells at the open
//       answer the same for each filler. The two typed-line cells of a ListPart differ: First() answers No on the part a
//       procedure filled and Yes on the part a subscriber filled. R1b: an OnAfterGetRecordEvent subscriber fills nothing.
//   R2  a manual subscriber to OnAfterGetCurrRecordEvent counts for a typed line, bound or not. R2b: a CardPart takes no
//       typed line without New().
//   R3  ListPart Find*/GoTo* answer No; used as a statement, FindFirstField and GoToKey raise, FindNextField does not.
//   R4  ListPart, typed line: FindFirstField finds it; FindNextField and GoToKey raise.
//   R5  CardPart Find* walk the whole table, the link is not applied. R5b: the same for GoToKey.
//   R6  Editable() of an unlinked part.   R7 the same with a const or filter link on a host without source table.
//   R8  the same on a host that stands on a stored record.
//   S_  a test that ends without closing the page.   T_ a quantity and then a key typed, then one step.
// BC versions: 27, 28, 29

page 72679 "LT CNR P TrigC"
{
    ApplicationArea = All;
    PageType = CardPart;
    SourceTable = "LT CNH Line";
    SourceTableTemporary = true;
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

    trigger OnOpenPage()
    var
        B: Record "LT CNH Line";
    begin
        B := Rec;
        Rec.Head := 'H1'; Rec."No." := 'T1'; Rec.Qty := 3; if Rec.Insert() then;
        Rec.Head := 'H2'; Rec."No." := 'T2'; Rec.Qty := 6; if Rec.Insert() then;
        Rec := B;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Ran := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Ran := true;
    end;

    var
        Ran: Boolean;
}

page 72680 "LT CNR P TrigL"
{
    ApplicationArea = All;
    PageType = ListPart;
    SourceTable = "LT CNH Line";
    SourceTableTemporary = true;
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
    var
        B: Record "LT CNH Line";
    begin
        B := Rec;
        Rec.Head := 'H1'; Rec."No." := 'T1'; Rec.Qty := 3; if Rec.Insert() then;
        Rec.Head := 'H2'; Rec."No." := 'T2'; Rec.Qty := 6; if Rec.Insert() then;
        Rec := B;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Ran := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Ran := true;
    end;

    var
        Ran: Boolean;
}

page 72681 "LT CNR P ProcC"
{
    ApplicationArea = All;
    PageType = CardPart;
    SourceTable = "LT CNH Line";
    SourceTableTemporary = true;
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

    procedure Fill()
    var
        B: Record "LT CNH Line";
    begin
        B := Rec;
        Rec.Head := 'H1'; Rec."No." := 'T1'; Rec.Qty := 3; if Rec.Insert() then;
        Rec.Head := 'H2'; Rec."No." := 'T2'; Rec.Qty := 6; if Rec.Insert() then;
        Rec := B;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Ran := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Ran := true;
    end;

    var
        Ran: Boolean;
}

page 72682 "LT CNR P ProcL"
{
    ApplicationArea = All;
    PageType = ListPart;
    SourceTable = "LT CNH Line";
    SourceTableTemporary = true;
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

    procedure Fill()
    var
        B: Record "LT CNH Line";
    begin
        B := Rec;
        Rec.Head := 'H1'; Rec."No." := 'T1'; Rec.Qty := 3; if Rec.Insert() then;
        Rec.Head := 'H2'; Rec."No." := 'T2'; Rec.Qty := 6; if Rec.Insert() then;
        Rec := B;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Ran := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Ran := true;
    end;

    var
        Ran: Boolean;
}

page 72683 "LT CNR P SOpenC"
{
    ApplicationArea = All;
    PageType = CardPart;
    SourceTable = "LT CNH Line";
    SourceTableTemporary = true;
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
        Ran := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Ran := true;
    end;

    var
        Ran: Boolean;
}

page 72684 "LT CNR P SCurrC"
{
    ApplicationArea = All;
    PageType = CardPart;
    SourceTable = "LT CNH Line";
    SourceTableTemporary = true;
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
        Ran := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Ran := true;
    end;

    var
        Ran: Boolean;
}

page 72685 "LT CNR P SCurrL"
{
    ApplicationArea = All;
    PageType = ListPart;
    SourceTable = "LT CNH Line";
    SourceTableTemporary = true;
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
        Ran := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Ran := true;
    end;

    var
        Ran: Boolean;
}

page 72686 "LT CNR P MCurrC"
{
    ApplicationArea = All;
    PageType = CardPart;
    SourceTable = "LT CNH Line";
    SourceTableTemporary = true;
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
        Ran := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Ran := true;
    end;

    var
        Ran: Boolean;
}

page 72687 "LT CNR P SGetC"
{
    ApplicationArea = All;
    PageType = CardPart;
    SourceTable = "LT CNH Line";
    SourceTableTemporary = true;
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
        Ran := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Ran := true;
    end;

    var
        Ran: Boolean;
}

page 72688 "LT CNR H TrigC"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNR P TrigC") { ApplicationArea = All; SubPageLink = Head = const('H1'); }
        }
    }
}

page 72689 "LT CNR H TrigL"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNR P TrigL") { ApplicationArea = All; SubPageLink = Head = const('H1'); }
        }
    }
}

page 72690 "LT CNR H ProcC"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNR P ProcC") { ApplicationArea = All; SubPageLink = Head = const('H1'); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Cst.Page.Fill();
                end;
            }
        }
    }
}

page 72691 "LT CNR H ProcL"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNR P ProcL") { ApplicationArea = All; SubPageLink = Head = const('H1'); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Cst.Page.Fill();
                end;
            }
        }
    }
}

page 72692 "LT CNR H SOpenC"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNR P SOpenC") { ApplicationArea = All; SubPageLink = Head = const('H1'); }
        }
    }
}

page 72693 "LT CNR H SCurrC"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNR P SCurrC") { ApplicationArea = All; SubPageLink = Head = const('H1'); }
        }
    }
}

page 72694 "LT CNR H SCurrL"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNR P SCurrL") { ApplicationArea = All; SubPageLink = Head = const('H1'); }
        }
    }
}

page 72695 "LT CNR H MCurrC"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNR P MCurrC") { ApplicationArea = All; SubPageLink = Head = const('H1'); }
        }
    }
}

page 72696 "LT CNR H SGetC"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNR P SGetC") { ApplicationArea = All; SubPageLink = Head = const('H1'); }
        }
    }
}

// R2: ListParts without any page trigger.
page 72697 "LT CNR P TypedS"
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
}

page 72698 "LT CNR P TypedM"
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
}

page 72699 "LT CNR H TypedS"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNR P TypedS") { ApplicationArea = All; SubPageLink = Head = const('H1'); }
        }
    }
}

page 72700 "LT CNR H TypedM"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNR P TypedM") { ApplicationArea = All; SubPageLink = Head = const('H1'); }
        }
    }
}

// S_: a ListPart with page triggers.
page 72701 "LT CNR P Trigs"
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
        Ran := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Ran := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Ran := true;
    end;

    var
        Ran: Boolean;
}

page 72702 "LT CNR H Trigs"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNR P Trigs") { ApplicationArea = All; SubPageLink = Head = const('H1'); }
        }
    }
}

// T_: parts that show the key and the quantity only, as the measured pages did.
page 72709 "LT CNR P KeyL"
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
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }
}

page 72710 "LT CNR P KeyC"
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
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }
}

page 72711 "LT CNR H KeyL"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNR P KeyL") { ApplicationArea = All; SubPageLink = Head = const('H1'); }
        }
    }
}

page 72712 "LT CNR H KeyC"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNR P KeyC") { ApplicationArea = All; SubPageLink = Head = const('H1'); }
        }
    }
}

// R6 to R8: hosts for Editable().
page 72703 "LT CNR H SrcCEdt"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PC Plain") { ApplicationArea = All; Editable = true; }
        }
    }
}

page 72704 "LT CNR H SrcL"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PL Plain") { ApplicationArea = All; }
        }
    }
}

page 72705 "LT CNR H NoSrcL"
{
    ApplicationArea = All;
    PageType = Card;
    layout
    {
        area(Content)
        {
            part(Cst; "LT CNH PL Plain") { ApplicationArea = All; }
        }
    }
}

page 72706 "LT CNR H NoSrcC1"
{
    ApplicationArea = All;
    PageType = Card;
    layout
    {
        area(Content)
        {
            part(Cst; "LT CNH PC Plain") { ApplicationArea = All; SubPageLink = Head = const('H1'); Editable = true; }
        }
    }
}

page 72707 "LT CNR H NoSrcCF"
{
    ApplicationArea = All;
    PageType = Card;
    layout
    {
        area(Content)
        {
            part(Cst; "LT CNH PC Plain") { ApplicationArea = All; SubPageLink = Kind = filter('K|X'); }
        }
    }
}

page 72708 "LT CNR H SrcCZ"
{
    ApplicationArea = All;
    PageType = Card;
    SourceTable = "LT CNH Head";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Cst; "LT CNH PC Plain") { ApplicationArea = All; SubPageLink = Head = const('ZZ'); }
        }
    }
}

codeunit 72680 "LT CNR Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"LT CNR P SOpenC", 'OnOpenPageEvent', '', false, false)]
    local procedure FillOnOpen(var Rec: Record "LT CNH Line")
    begin
        FillPart(Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT CNR P SCurrC", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure FillOnCurrCard(var Rec: Record "LT CNH Line")
    begin
        FillPart(Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT CNR P SCurrL", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure FillOnCurrList(var Rec: Record "LT CNH Line")
    begin
        FillPart(Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT CNR P SGetC", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure FillOnGet(var Rec: Record "LT CNH Line")
    begin
        FillPart(Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT CNR P TypedS", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure OnCurrTyped(var Rec: Record "LT CNH Line")
    begin
        if Rec.Head = '' then;
    end;

    local procedure FillPart(var Rec: Record "LT CNH Line")
    var
        B: Record "LT CNH Line";
    begin
        B := Rec;
        Rec.Head := 'H1'; Rec."No." := 'T1'; Rec.Qty := 3; if Rec.Insert() then;
        Rec.Head := 'H2'; Rec."No." := 'T2'; Rec.Qty := 6; if Rec.Insert() then;
        Rec := B;
    end;
}

codeunit 72681 "LT CNR Manual Fill"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Page, Page::"LT CNR P MCurrC", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure FillOnCurr(var Rec: Record "LT CNH Line")
    var
        B: Record "LT CNH Line";
    begin
        B := Rec;
        Rec.Head := 'H1'; Rec."No." := 'T1'; Rec.Qty := 3; if Rec.Insert() then;
        Rec.Head := 'H2'; Rec."No." := 'T2'; Rec.Qty := 6; if Rec.Insert() then;
        Rec := B;
    end;
}

codeunit 72682 "LT CNR Manual Typed"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Page, Page::"LT CNR P TypedM", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure OnCurr(var Rec: Record "LT CNH Line")
    begin
        if Rec.Head = '' then;
    end;
}

codeunit 72684 "LT CNR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    // R1: a temporary part filled by its own OnOpenPage, a page procedure or a subscriber.
    [Test]
    procedure R1_OwnTrigger_CardPart()
    var
        TP: TestPage "LT CNR H TrigC";
        S: Text;
    begin
        Init(false, true);
        TP.OpenEdit();
        S := 'open';
        S += ' First=' + Format(TP.Cst.First()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' Next=' + Format(TP.Cst.Next()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        Check(S + ' tbl=' + Dump(), 'open First=No v=/// Next=Yes v=H1/T1/3.00/ tbl=H1/L1/8/K,H2/M1/4/X,');
    end;

    [Test]
    procedure R1_OwnTrigger_ListPart()
    var
        TP: TestPage "LT CNR H TrigL";
        S: Text;
    begin
        Init(false, true);
        TP.OpenEdit();
        S := 'open';
        S += ' First=' + Format(TP.Cst.First()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' Next=' + Format(TP.Cst.Next()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        Check(S + ' tbl=' + Dump(), 'open First=No v=//0.00/ Next=No v=//0.00/ tbl=H1/L1/8/K,H2/M1/4/X,');
    end;

    [Test]
    procedure R1_PageProcedure_CardPart()
    var
        TP: TestPage "LT CNR H ProcC";
        S: Text;
    begin
        Init(false, true);
        TP.OpenEdit();
        S := 'open';
        TP.Fill.Invoke();
        S += ' Fill v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' First=' + Format(TP.Cst.First()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' Next=' + Format(TP.Cst.Next()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        Check(S + ' tbl=' + Dump(), 'open Fill v=/// First=No v=/// Next=Yes v=H1/T1/3.00/ tbl=H1/L1/8/K,H2/M1/4/X,');
    end;

    [Test]
    procedure R1_OpenPageSubscriber_CardPart()
    var
        TP: TestPage "LT CNR H SOpenC";
        S: Text;
    begin
        Init(false, true);
        TP.OpenEdit();
        S := 'open';
        S += ' First=' + Format(TP.Cst.First()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' Next=' + Format(TP.Cst.Next()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        Check(S + ' tbl=' + Dump(), 'open First=No v=/// Next=Yes v=H1/T1/3.00/ tbl=H1/L1/8/K,H2/M1/4/X,');
    end;

    [Test]
    procedure R1_CurrRecordSubscriber_CardPart()
    var
        TP: TestPage "LT CNR H SCurrC";
        S: Text;
    begin
        Init(false, true);
        TP.OpenEdit();
        S := 'open';
        S += ' First=' + Format(TP.Cst.First()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' Next=' + Format(TP.Cst.Next()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        Check(S + ' tbl=' + Dump(), 'open First=No v=/// Next=Yes v=H1/T1/3.00/ tbl=H1/L1/8/K,H2/M1/4/X,');
    end;

    [Test]
    procedure R1_BoundManualSubscriber_CardPart()
    var
        TP: TestPage "LT CNR H MCurrC";
        Sub: Codeunit "LT CNR Manual Fill";
        S: Text;
    begin
        Init(false, true);
        BindSubscription(Sub);
        TP.OpenEdit();
        S := 'open';
        S += ' First=' + Format(TP.Cst.First()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' Next=' + Format(TP.Cst.Next()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        Check(S + ' tbl=' + Dump(), 'open First=No v=/// Next=Yes v=H1/T1/3.00/ tbl=H1/L1/8/K,H2/M1/4/X,');
    end;

    [Test]
    procedure R1b_GetRecordSubscriber_FillsNothing()
    var
        TP: TestPage "LT CNR H SGetC";
        S: Text;
    begin
        Init(false, true);
        TP.OpenEdit();
        S := 'open';
        S += ' First=' + Format(TP.Cst.First()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' Next=' + Format(TP.Cst.Next()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        Check(S + ' tbl=' + Dump(), 'open First=No v=/// Next=No v=/// tbl=H1/L1/8/K,H2/M1/4/X,');
    end;

    // A typed line on a temporary part that a procedure or a subscriber filled.
    [Test]
    procedure R1_TypedLine_ProcedureFilledListPart()
    var
        TP: TestPage "LT CNR H ProcL";
        S: Text;
    begin
        Init(false, true);
        TP.OpenEdit();
        TP.Fill.Invoke();
        TP.Cst.Qty.SetValue(5);
        S := 'Set v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' First=' + Format(TP.Cst.First()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' Next=' + Format(TP.Cst.Next()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' Last=' + Format(TP.Cst.Last()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        Check(S + ' tbl=' + Dump(), 'Set v=//5.00/ First=No v=//5.00/ Next=Yes v=//0.00/ Last=No v=//0.00/ tbl=H1/L1/8/K,H2/M1/4/X,');
    end;

    [Test]
    procedure R1_TypedLine_SubscriberFilledListPart()
    var
        TP: TestPage "LT CNR H SCurrL";
        S: Text;
    begin
        Init(false, true);
        TP.OpenEdit();
        TP.Cst.Qty.SetValue(5);
        S := 'Set v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' First=' + Format(TP.Cst.First()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' Next=' + Format(TP.Cst.Next()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' Last=' + Format(TP.Cst.Last()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        Check(S + ' tbl=' + Dump(), 'Set v=//5.00/ First=Yes v=//5.00/ Next=Yes v=//0.00/ Last=No v=//0.00/ tbl=H1/L1/8/K,H2/M1/4/X,');
    end;

    // R2: Last() after a typed line, by who listens to OnAfterGetCurrRecordEvent.
    [Test]
    procedure R2_NoSubscriber_LastYes()
    var
        TP: TestPage "LT CNH KL1 Plain";
        S: Text;
    begin
        Init(false, true);
        TP.OpenEdit();
        TP.Cst.Qty.SetValue(5);
        S := 'open Set v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' Last=' + Format(TP.Cst.Last()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        Check(S + ' tbl=' + Dump(), 'open Set v=//5.00/ Last=Yes v=//5.00/ tbl=//5/,H1/L1/8/K,H2/M1/4/X,');
    end;

    [Test]
    procedure R2_StaticSubscriber_LastNo()
    var
        TP: TestPage "LT CNR H TypedS";
        S: Text;
    begin
        Init(false, true);
        TP.OpenEdit();
        TP.Cst.Qty.SetValue(5);
        S := 'open Set v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' Last=' + Format(TP.Cst.Last()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        Check(S + ' tbl=' + Dump(), 'open Set v=//5.00/ Last=No v=//0.00/ tbl=//5/,H1/L1/8/K,H2/M1/4/X,');
    end;

    [Test]
    procedure R2_UnboundManualSubscriber_LastNo()
    var
        TP: TestPage "LT CNR H TypedM";
        S: Text;
    begin
        Init(false, true);
        TP.OpenEdit();
        TP.Cst.Qty.SetValue(5);
        S := 'open Set v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' Last=' + Format(TP.Cst.Last()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        Check(S + ' tbl=' + Dump(), 'open Set v=//5.00/ Last=No v=//0.00/ tbl=//5/,H1/L1/8/K,H2/M1/4/X,');
    end;

    [Test]
    procedure R2_BoundManualSubscriber_LastNo()
    var
        TP: TestPage "LT CNR H TypedM";
        Sub: Codeunit "LT CNR Manual Typed";
        S: Text;
    begin
        Init(false, true);
        BindSubscription(Sub);
        TP.OpenEdit();
        TP.Cst.Qty.SetValue(5);
        S := 'open Set v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' Last=' + Format(TP.Cst.Last()) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        Check(S + ' tbl=' + Dump(), 'open Set v=//5.00/ Last=No v=//0.00/ tbl=//5/,H1/L1/8/K,H2/M1/4/X,');
    end;

    [Test]
    procedure R2b_CardPart_NoTypedLineWithoutNew()
    var
        TP: TestPage "LT CNH KC1 Plain";
    begin
        Init(false, true);
        TP.OpenEdit();
        asserterror TP.Cst.Qty.SetValue(5);
        Check(GetLastErrorText(), 'The row does not exist on the TestPage.');
    end;

    // R3: ListPart, no typed line.
    [Test]
    procedure R3_ListPart_FindFirstFieldRaises()
    var
        TP: TestPage "LT CNH KL1 Plain";
    begin
        InitTwo();
        TP.OpenEdit();
        Commit();
        asserterror begin TP.Cst.FindFirstField(TP.Cst."No.", 'L1'); Error('NOERR'); end;
        Check('open FFs={' + GetLastErrorText() + '} v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value) + ' tbl=' + Dump(),
            'open FFs={The row does not exist on the TestPage.} v=//0.00/ tbl=H1/L1/8/K,H1/L2/8/K,H2/M1/4/X,');
    end;

    [Test]
    procedure R3_ListPart_FindFirstFieldRaises_NoMatchingLine()
    var
        TP: TestPage "LT CNH KL1 Plain";
    begin
        Init(false, false);
        TP.OpenEdit();
        Commit();
        asserterror begin TP.Cst.FindFirstField(TP.Cst."No.", 'L1'); Error('NOERR'); end;
        Check('open FFs={' + GetLastErrorText() + '} v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value) + ' tbl=' + Dump(),
            'open FFs={The row does not exist on the TestPage.} v=//0.00/ tbl=H2/M1/4/X,');
    end;

    [Test]
    procedure R3_ListPart_FindNextFieldDoesNotRaise()
    var
        TP: TestPage "LT CNH KL1 Plain";
    begin
        InitTwo();
        TP.OpenEdit();
        Commit();
        asserterror begin TP.Cst.FindNextField(TP.Cst."No.", 'L1'); Error('NOERR'); end;
        Check('open FNs={' + GetLastErrorText() + '} v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value) + ' tbl=' + Dump(),
            'open FNs={NOERR} v=//0.00/ tbl=H1/L1/8/K,H1/L2/8/K,H2/M1/4/X,');
    end;

    [Test]
    procedure R3_ListPart_GoToKeyRaises()
    var
        TP: TestPage "LT CNH KL1 Plain";
    begin
        InitTwo();
        TP.OpenEdit();
        Commit();
        asserterror begin TP.Cst.GoToKey('H1', 'L1'); Error('NOERR'); end;
        Check('open GKs={' + GetLastErrorText() + '} v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value) + ' tbl=' + Dump(),
            'open GKs={The row does not exist on the TestPage.} v=//0.00/ tbl=H1/L1/8/K,H1/L2/8/K,H2/M1/4/X,');
    end;

    // R4: ListPart, a typed line.
    [Test]
    procedure R4_TypedLine_FindFirstFieldFindsIt()
    var
        TP: TestPage "LT CNH KL1 Plain";
        S: Text;
    begin
        Init(false, false);
        TP.OpenEdit();
        TP.Cst."No.".SetValue('L1');
        S := 'open Ky v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        S += ' FFu=' + Format(TP.Cst.FindFirstField(TP.Cst."No.", 'L1')) + ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        Check(S + ' tbl=' + Dump(), 'open Ky v=/L1/0.00/ FFu=Yes v=/L1/0.00/ tbl=H2/M1/4/X,');
    end;

    [Test]
    procedure R4_TypedLine_FindNextFieldRaises()
    var
        TP: TestPage "LT CNH KL1 Plain";
        S: Text;
    begin
        Init(false, false);
        TP.OpenEdit();
        TP.Cst."No.".SetValue('L1');
        S := 'open Ky v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        Commit();
        asserterror begin TP.Cst.FindNextField(TP.Cst."No.", 'L1'); Error('NOERR'); end;
        S += ' FNs={' + GetLastErrorText() + '} v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        Check(S + ' tbl=' + Dump(), 'open Ky v=/L1/0.00/ FNs={The row does not exist on the TestPage.} v=/L1/0.00/ tbl=H2/M1/4/X,');
    end;

    [Test]
    procedure R4_TypedLine_GoToKeyRaises()
    var
        TP: TestPage "LT CNH KL1 Plain";
        S: Text;
    begin
        Init(false, false);
        TP.OpenEdit();
        TP.Cst."No.".SetValue('L1');
        S := 'open Ky v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        Commit();
        asserterror begin TP.Cst.GoToKey('H1', 'L1'); Error('NOERR'); end;
        S += ' GKs={' + GetLastErrorText() + '} v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        Check(S + ' tbl=' + Dump(), 'open Ky v=/L1/0.00/ GKs={The row does not exist on the TestPage.} v=/L1/0.00/ tbl=H2/M1/4/X,');
    end;

    // R5: CardPart, Find* and GoToKey walk the whole table.
    [Test]
    procedure R5_CardPart_FindFirstFieldFinds()
    var
        TP: TestPage "LT CNH KC1 Plain";
        S: Text;
    begin
        InitTwo();
        TP.OpenEdit();
        S := 'open FFu=' + Format(TP.Cst.FindFirstField(TP.Cst."No.", 'L1'));
        S += ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        Check(S + ' tbl=' + Dump(), 'open FFu=Yes v=H1/L1/8.00/K tbl=H1/L1/8/K,H1/L2/8/K,H2/M1/4/X,');
    end;

    [Test]
    procedure R5_CardPart_FindNextFieldNotFoundEndsOnLastRow()
    var
        TP: TestPage "LT CNH KC1 Plain";
    begin
        Init(false, false);
        TP.OpenEdit();
        Commit();
        asserterror begin TP.Cst.FindNextField(TP.Cst."No.", 'L1'); Error('NOERR'); end;
        Check('open FNs={' + GetLastErrorText() + '} v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value) + ' tbl=' + Dump(),
            'open FNs={The row does not exist on the TestPage.} v=H2/M1/4.00/X tbl=H2/M1/4/X,');
    end;

    [Test]
    procedure R5_CardPart_FindPreviousFieldFromNoRow()
    var
        TP: TestPage "LT CNH KC1 Plain";
        S: Text;
    begin
        Init(false, false);
        TP.OpenEdit();
        S := 'open FPu=' + Format(TP.Cst.FindPreviousField(TP.Cst."No.", 'L1'));
        S += ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        Check(S + ' tbl=' + Dump(), 'open FPu=No v=/// tbl=H2/M1/4/X,');
    end;

    [Test]
    procedure R5b_CardPart_GoToKeyExisting()
    var
        TP: TestPage "LT CNH KC1 Plain";
        S: Text;
    begin
        InitTwo();
        TP.OpenEdit();
        S := 'open GKu=' + Format(TP.Cst.GoToKey('H1', 'L1'));
        S += ' v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value);
        Check(S + ' tbl=' + Dump(), 'open GKu=Yes v=H1/L1/8.00/K tbl=H1/L1/8/K,H1/L2/8/K,H2/M1/4/X,');
    end;

    [Test]
    procedure R5b_CardPart_GoToKeyMissingRaises()
    var
        TP: TestPage "LT CNH KC1 Plain";
    begin
        Init(false, false);
        TP.OpenEdit();
        Commit();
        asserterror begin TP.Cst.GoToKey('H1', 'L1'); Error('NOERR'); end;
        Check('open GKs={' + GetLastErrorText() + '} v=' + Row(TP.Cst.Head.Value, TP.Cst."No.".Value, TP.Cst.Qty.Value, TP.Cst.Kind.Value) + ' tbl=' + Dump(),
            'open GKs={The row does not exist on the TestPage.} v=H2/M1/4.00/X tbl=H2/M1/4/X,');
    end;

    // R6: Editable() of an unlinked part.
    [Test]
    procedure R6_CardPartWithoutRow_EditModeNotEditable()
    var
        TP: TestPage "LT CNR H SrcCEdt";
    begin
        InitEmpty();
        TP.OpenEdit();
        Check('open Ed=' + Format(TP.Cst.Qty.Editable()) + ' tbl=' + Dump(), 'open Ed=No tbl=');
    end;

    [Test]
    procedure R6_HostWithSourceTable_ViewModeNotEditable()
    var
        TP: TestPage "LT CNR H SrcL";
    begin
        Init(false, true);
        TP.OpenView();
        Check('open Ed=' + Format(TP.Cst.Qty.Editable()) + ' tbl=' + Dump(), 'open Ed=No tbl=H1/L1/8/K,H2/M1/4/X,');
    end;

    [Test]
    procedure R6_HostWithoutSourceTable_ViewModeEditable()
    var
        TP: TestPage "LT CNR H NoSrcL";
    begin
        Init(false, true);
        TP.OpenView();
        Check('open Ed=' + Format(TP.Cst.Qty.Editable()) + ' tbl=' + Dump(), 'open Ed=Yes tbl=H1/L1/8/K,H2/M1/4/X,');
    end;

    [Test]
    procedure R6_PartEditable_NotInViewMode()
    var
        TP: TestPage "LT CNR H SrcL";
    begin
        Init(false, true);
        TP.OpenView();
        Check('open EdP=' + Format(TP.Cst.Editable()) + ' tbl=' + Dump(), 'open EdP=No tbl=H1/L1/8/K,H2/M1/4/X,');
    end;

    // R7: const or filter link on a host without source table.
    [Test]
    procedure R7_ConstLink_NoSourceHost_ViewModeEditable()
    var
        TP: TestPage "LT CNR H NoSrcC1";
    begin
        Init(false, true);
        TP.OpenView();
        Check('open Ed=' + Format(TP.Cst.Qty.Editable()) + ' tbl=' + Dump(), 'open Ed=Yes tbl=H1/L1/8/K,H2/M1/4/X,');
    end;

    [Test]
    procedure R7_FilterLink_CardPartWithoutRow_NotEditable()
    var
        TP: TestPage "LT CNR H NoSrcCF";
    begin
        InitEmpty();
        TP.OpenEdit();
        Check('open Ed=' + Format(TP.Cst.Qty.Editable()) + ' tbl=' + Dump(), 'open Ed=No tbl=');
    end;

    // R8: the host stands on a stored record, so the link is applied.
    [Test]
    procedure R8_StoredHost_CardPartWithoutRow_NotEditable()
    var
        TP: TestPage "LT CNR H SrcCZ";
    begin
        Init(true, true);
        TP.OpenEdit();
        Check('open Ed=' + Format(TP.Cst.Qty.Editable()) + ' tbl=' + Dump(), 'open Ed=No tbl=H1/L1/8/K,H2/M1/4/X,');
    end;

    // S_: the test's procedure ends without closing the page; what is stored afterwards.
    [Test]
    procedure S_SetNextKySet_NotClosed()
    begin
        Init(false, true);
        Commit();
        TypeSetNextKySet();
        Check(Dump(), '//5/,/K1/5/,H1/L1/8/K,H2/M1/4/X,');
    end;

    [Test]
    procedure S_SetNextKy_NotClosed()
    begin
        Init(false, true);
        Commit();
        TypeSetNextKy();
        Check(Dump(), '//5/,/K1/0/,H1/L1/8/K,H2/M1/4/X,');
    end;

    [Test]
    procedure S_Set_NotClosed()
    begin
        Init(false, true);
        Commit();
        TypeSet();
        Check(Dump(), '//5/,H1/L1/8/K,H2/M1/4/X,');
    end;

    [Test]
    procedure S_NewSet_NotClosed()
    begin
        Init(false, true);
        Commit();
        TypeNewSet();
        Check(Dump(), '//5/,H1/L1/8/K,H2/M1/4/X,');
    end;

    // T_: a quantity and then the key of a new line typed, then one step. L = ListPart, C = CardPart;
    // N = New() first, O = no New().
    [Test]
    procedure T_ListPart_New_First()
    var
        TP: TestPage "LT CNR H KeyL";
        S: Text;
    begin
        InitKeyLine();
        TP.OpenEdit();
        TP.Cst.New();
        TP.Cst.Qty.SetValue(1);
        TP.Cst."No.".SetValue('L2');
        S := 'First=' + Format(TP.Cst.First());
        S += ' ' + StrSubstNo('%1/%2', TP.Cst."No.".Value, TP.Cst.Qty.Value);
        Check(S + ' t=' + Keys(), 'First=No /0.00 t=/L2/1,H1/L1/0,');
    end;

    [Test]
    procedure T_ListPart_New_Next()
    var
        TP: TestPage "LT CNR H KeyL";
        S: Text;
    begin
        InitKeyLine();
        TP.OpenEdit();
        TP.Cst.New();
        TP.Cst.Qty.SetValue(1);
        TP.Cst."No.".SetValue('L2');
        S := 'Next=' + Format(TP.Cst.Next());
        S += ' ' + StrSubstNo('%1/%2', TP.Cst."No.".Value, TP.Cst.Qty.Value);
        Check(S + ' t=' + Keys(), 'Next=Yes /0.00 t=/L2/1,H1/L1/0,');
    end;

    [Test]
    procedure T_ListPart_New_Last()
    var
        TP: TestPage "LT CNR H KeyL";
        S: Text;
    begin
        InitKeyLine();
        TP.OpenEdit();
        TP.Cst.New();
        TP.Cst.Qty.SetValue(1);
        TP.Cst."No.".SetValue('L2');
        S := 'Last=' + Format(TP.Cst.Last());
        S += ' ' + StrSubstNo('%1/%2', TP.Cst."No.".Value, TP.Cst.Qty.Value);
        Check(S + ' t=' + Keys(), 'Last=Yes L2/1.00 t=/L2/1,H1/L1/0,');
    end;

    [Test]
    procedure T_CardPart_New_First()
    var
        TP: TestPage "LT CNR H KeyC";
        S: Text;
    begin
        InitKeyLine();
        TP.OpenEdit();
        TP.Cst.New();
        TP.Cst.Qty.SetValue(1);
        TP.Cst."No.".SetValue('L2');
        S := 'First=' + Format(TP.Cst.First());
        S += ' ' + StrSubstNo('%1/%2', TP.Cst."No.".Value, TP.Cst.Qty.Value);
        Check(S + ' t=' + Keys(), 'First=No / t=//1,H1/L1/0,');
    end;

    [Test]
    procedure T_CardPart_New_Next()
    var
        TP: TestPage "LT CNR H KeyC";
        S: Text;
    begin
        InitKeyLine();
        TP.OpenEdit();
        TP.Cst.New();
        TP.Cst.Qty.SetValue(1);
        TP.Cst."No.".SetValue('L2');
        S := 'Next=' + Format(TP.Cst.Next());
        S += ' ' + StrSubstNo('%1/%2', TP.Cst."No.".Value, TP.Cst.Qty.Value);
        Check(S + ' t=' + Keys(), 'Next=Yes L1/0.00 t=//1,H1/L1/0,');
    end;

    [Test]
    procedure T_CardPart_New_Last()
    var
        TP: TestPage "LT CNR H KeyC";
        S: Text;
    begin
        InitKeyLine();
        TP.OpenEdit();
        TP.Cst.New();
        TP.Cst.Qty.SetValue(1);
        TP.Cst."No.".SetValue('L2');
        S := 'Last=' + Format(TP.Cst.Last());
        S += ' ' + StrSubstNo('%1/%2', TP.Cst."No.".Value, TP.Cst.Qty.Value);
        Check(S + ' t=' + Keys(), 'Last=No /1.00 t=//0,H1/L1/0,');
    end;

    [Test]
    procedure T_ListPart_NoNew_First()
    var
        TP: TestPage "LT CNR H KeyL";
        S: Text;
    begin
        InitKeyLine();
        TP.OpenEdit();
        TP.Cst.Qty.SetValue(1);
        TP.Cst."No.".SetValue('L2');
        S := 'First=' + Format(TP.Cst.First());
        S += ' ' + StrSubstNo('%1/%2', TP.Cst."No.".Value, TP.Cst.Qty.Value);
        Check(S + ' t=' + Keys(), 'First=Yes /1.00 t=//0,H1/L1/0,');
    end;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        Observer.Observe('r', Actual);
        Observer.Expect('r', Expected);
        Observer.Verify();
    end;

    local procedure Row(Head: Text; No: Text; Qty: Text; Kind: Text): Text
    begin
        exit(StrSubstNo('%1/%2/%3/%4', Head, No, Qty, Kind));
    end;

    local procedure TypeSetNextKySet()
    var
        TP: TestPage "LT CNR H Trigs";
    begin
        TP.OpenEdit();
        TP.Cst.Qty.SetValue(5);
        TP.Cst.Next();
        TP.Cst."No.".SetValue('K1');
        TP.Cst.Qty.SetValue(5);
    end;

    local procedure TypeSetNextKy()
    var
        TP: TestPage "LT CNR H Trigs";
    begin
        TP.OpenEdit();
        TP.Cst.Qty.SetValue(5);
        TP.Cst.Next();
        TP.Cst."No.".SetValue('K1');
    end;

    local procedure TypeSet()
    var
        TP: TestPage "LT CNR H Trigs";
    begin
        TP.OpenEdit();
        TP.Cst.Qty.SetValue(5);
    end;

    local procedure TypeNewSet()
    var
        TP: TestPage "LT CNR H Trigs";
    begin
        TP.OpenEdit();
        TP.Cst.New();
        TP.Cst.Qty.SetValue(5);
    end;

    local procedure InitEmpty()
    var
        Line: Record "LT CNH Line";
        Head: Record "LT CNH Head";
    begin
        Line.DeleteAll();
        Head.DeleteAll();
    end;

    // The line H2/M1 the link excludes, plus on request the host record H1 and the line H1/L1.
    local procedure Init(WithHead: Boolean; WithLine: Boolean)
    var
        Head: Record "LT CNH Head";
    begin
        InitEmpty();
        if WithHead then begin
            Head."No." := 'H1';
            Head.Insert();
        end;
        if WithLine then
            Ins('H1', 'L1', 8, 'K');
        Ins('H2', 'M1', 4, 'X');
    end;

    local procedure InitTwo()
    begin
        Init(false, true);
        Ins('H1', 'L2', 8, 'K');
    end;

    local procedure InitKeyLine()
    begin
        InitEmpty();
        Ins('H1', 'L1', 0, '');
    end;

    local procedure Ins(Head: Code[10]; No: Code[10]; Qty: Decimal; Kind: Code[10])
    var
        Line: Record "LT CNH Line";
    begin
        Line.Head := Head;
        Line."No." := No;
        Line.Qty := Qty;
        Line.Kind := Kind;
        Line.Insert();
    end;

    local procedure Dump() R: Text
    var
        Line: Record "LT CNH Line";
    begin
        if Line.FindSet() then
            repeat
                R += StrSubstNo('%1/%2/%3/%4,', Line.Head, Line."No.", Line.Qty, Line.Kind);
            until Line.Next() = 0;
    end;

    local procedure Keys() R: Text
    var
        Line: Record "LT CNH Line";
    begin
        if Line.FindSet() then
            repeat
                R += StrSubstNo('%1/%2/%3,', Line.Head, Line."No.", Line.Qty);
            until Line.Next() = 0;
    end;
}
