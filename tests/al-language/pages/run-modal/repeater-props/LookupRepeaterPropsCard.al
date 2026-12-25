// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-freezecolumn-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: table "PLR Row" of LookupRepeaterPropsCommon.al, own pages and test codeunit, Library Assert.
// Probe (values observed on BC 28.5 on 2026-12-25; not observed on BC 27 or 29). Area: what a repeater with Editable = false, FreezeColumn or IndentationColumn with ShowAsTree does on a modal page with PageType Card.
// Cells: repeater properties NotEditableFreeze, FreezeNotEditable, NotEditableTree, TreeNotEditable (both properties, in that
//   order), Freeze, Tree, NotEditable. Page: PlainPage, PageNotEditable (Editable = false), InsertNotAllowed.
//   EmptyTable: whether P.OK().Enabled() raises (ok=no) on an empty table, the returned Action, the record as Code/Name/Grp.
//   CancelRowLeftFilter: the caller filters Grp = C and holds Name 'caller'; the handler moves row A to Grp X and invokes
//   Cancel. Expected: the returned Action and the record.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

page 77150 "PLR C NotEditableFreeze pl"
{
    PageType = Card;
    SourceTable = "PLR Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                Editable = false; FreezeColumn = "Code";
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

page 77151 "PLR C NotEditableFreeze pe"
{
    PageType = Card;
    SourceTable = "PLR Row";
    ApplicationArea = All;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                Editable = false; FreezeColumn = "Code";
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

page 77152 "PLR C NotEditableFreeze pi"
{
    PageType = Card;
    SourceTable = "PLR Row";
    ApplicationArea = All;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                Editable = false; FreezeColumn = "Code";
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

page 77153 "PLR C FreezeNotEditable pl"
{
    PageType = Card;
    SourceTable = "PLR Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                FreezeColumn = "Code"; Editable = false;
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

page 77154 "PLR C FreezeNotEditable pe"
{
    PageType = Card;
    SourceTable = "PLR Row";
    ApplicationArea = All;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                FreezeColumn = "Code"; Editable = false;
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

page 77155 "PLR C FreezeNotEditable pi"
{
    PageType = Card;
    SourceTable = "PLR Row";
    ApplicationArea = All;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                FreezeColumn = "Code"; Editable = false;
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

page 77156 "PLR C NotEditableTree pl"
{
    PageType = Card;
    SourceTable = "PLR Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                Editable = false; IndentationColumn = Rec.Num; ShowAsTree = true;
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

page 77157 "PLR C NotEditableTree pe"
{
    PageType = Card;
    SourceTable = "PLR Row";
    ApplicationArea = All;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                Editable = false; IndentationColumn = Rec.Num; ShowAsTree = true;
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

page 77158 "PLR C NotEditableTree pi"
{
    PageType = Card;
    SourceTable = "PLR Row";
    ApplicationArea = All;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                Editable = false; IndentationColumn = Rec.Num; ShowAsTree = true;
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

page 77159 "PLR C TreeNotEditable pl"
{
    PageType = Card;
    SourceTable = "PLR Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                IndentationColumn = Rec.Num; ShowAsTree = true; Editable = false;
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

page 77160 "PLR C TreeNotEditable pe"
{
    PageType = Card;
    SourceTable = "PLR Row";
    ApplicationArea = All;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                IndentationColumn = Rec.Num; ShowAsTree = true; Editable = false;
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

page 77161 "PLR C TreeNotEditable pi"
{
    PageType = Card;
    SourceTable = "PLR Row";
    ApplicationArea = All;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                IndentationColumn = Rec.Num; ShowAsTree = true; Editable = false;
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

page 77162 "PLR C Freeze pl"
{
    PageType = Card;
    SourceTable = "PLR Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                FreezeColumn = "Code";
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

page 77163 "PLR C Freeze pe"
{
    PageType = Card;
    SourceTable = "PLR Row";
    ApplicationArea = All;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                FreezeColumn = "Code";
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

page 77164 "PLR C Freeze pi"
{
    PageType = Card;
    SourceTable = "PLR Row";
    ApplicationArea = All;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                FreezeColumn = "Code";
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

page 77165 "PLR C Tree pl"
{
    PageType = Card;
    SourceTable = "PLR Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                IndentationColumn = Rec.Num; ShowAsTree = true;
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

page 77166 "PLR C Tree pe"
{
    PageType = Card;
    SourceTable = "PLR Row";
    ApplicationArea = All;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                IndentationColumn = Rec.Num; ShowAsTree = true;
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

page 77167 "PLR C Tree pi"
{
    PageType = Card;
    SourceTable = "PLR Row";
    ApplicationArea = All;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                IndentationColumn = Rec.Num; ShowAsTree = true;
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

page 77168 "PLR C NotEditable pl"
{
    PageType = Card;
    SourceTable = "PLR Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                Editable = false;
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

page 77169 "PLR C NotEditable pe"
{
    PageType = Card;
    SourceTable = "PLR Row";
    ApplicationArea = All;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                Editable = false;
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

page 77170 "PLR C NotEditable pi"
{
    PageType = Card;
    SourceTable = "PLR Row";
    ApplicationArea = All;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                Editable = false;
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

codeunit 76647 "PLR Repeater Props C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Got: Text;
        A: Action;

    local procedure Seed(var Row: Record "PLR Row")
    begin
        Row.DeleteAll();
        Row.Init();
        Row."Code" := 'A';
        Row.Name := 'stored';
        Row.Grp := 'C';
        Row.Insert();
        Commit();
        Row.Get('A');
        Row.SetRange(Grp, 'C');
        Row.Name := 'caller';
    end;

    local procedure LeaveView()
    var
        Row: Record "PLR Row";
    begin
        Row.Get('A');
        Row.Grp := 'X';
        Row.Modify();
    end;

    local procedure Show(Row: Record "PLR Row"): Text
    begin
        exit(Row."Code" + '/' + Row.Name + '/' + Row.Grp);
    end;

    [Test]
    [HandlerFunctions('ENotEditableFreezePlainPage')]
    procedure EmptyTable_NotEditableFreeze_PlainPage()
    var
        Row: Record "PLR Row";
    begin
        Row.DeleteAll();
        Commit();
        Clear(Row);
        Got := '';
        A := Page.RunModal(Page::"PLR C NotEditableFreeze pl", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_NotEditableFreeze_PlainPage');
    end;

    [ModalPageHandler]
    procedure ENotEditableFreezePlainPage(var P: TestPage "PLR C NotEditableFreeze pl")
    begin
        if TryOkNotEditableFreezePlainPage(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkNotEditableFreezePlainPage(var P: TestPage "PLR C NotEditableFreeze pl")
    var
        B: Boolean;
    begin
        B := P.OK().Enabled();
    end;

    [Test]
    [HandlerFunctions('LNotEditableFreezePlainPage')]
    procedure CancelRowLeftFilter_NotEditableFreeze_PlainPage()
    var
        Row: Record "PLR Row";
    begin
        Seed(Row);
        A := Page.RunModal(Page::"PLR C NotEditableFreeze pl", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_NotEditableFreeze_PlainPage');
    end;

    [ModalPageHandler]
    procedure LNotEditableFreezePlainPage(var P: TestPage "PLR C NotEditableFreeze pl")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('ENotEditableFreezePageNotEditable')]
    procedure EmptyTable_NotEditableFreeze_PageNotEditable()
    var
        Row: Record "PLR Row";
    begin
        Row.DeleteAll();
        Commit();
        Clear(Row);
        Got := '';
        A := Page.RunModal(Page::"PLR C NotEditableFreeze pe", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_NotEditableFreeze_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure ENotEditableFreezePageNotEditable(var P: TestPage "PLR C NotEditableFreeze pe")
    begin
        if TryOkNotEditableFreezePageNotEditable(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkNotEditableFreezePageNotEditable(var P: TestPage "PLR C NotEditableFreeze pe")
    var
        B: Boolean;
    begin
        B := P.OK().Enabled();
    end;

    [Test]
    [HandlerFunctions('LNotEditableFreezePageNotEditable')]
    procedure CancelRowLeftFilter_NotEditableFreeze_PageNotEditable()
    var
        Row: Record "PLR Row";
    begin
        Seed(Row);
        A := Page.RunModal(Page::"PLR C NotEditableFreeze pe", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_NotEditableFreeze_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure LNotEditableFreezePageNotEditable(var P: TestPage "PLR C NotEditableFreeze pe")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('ENotEditableFreezeInsertNotAllowed')]
    procedure EmptyTable_NotEditableFreeze_InsertNotAllowed()
    var
        Row: Record "PLR Row";
    begin
        Row.DeleteAll();
        Commit();
        Clear(Row);
        Got := '';
        A := Page.RunModal(Page::"PLR C NotEditableFreeze pi", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_NotEditableFreeze_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure ENotEditableFreezeInsertNotAllowed(var P: TestPage "PLR C NotEditableFreeze pi")
    begin
        if TryOkNotEditableFreezeInsertNotAllowed(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkNotEditableFreezeInsertNotAllowed(var P: TestPage "PLR C NotEditableFreeze pi")
    var
        B: Boolean;
    begin
        B := P.OK().Enabled();
    end;

    [Test]
    [HandlerFunctions('LNotEditableFreezeInsertNotAllowed')]
    procedure CancelRowLeftFilter_NotEditableFreeze_InsertNotAllowed()
    var
        Row: Record "PLR Row";
    begin
        Seed(Row);
        A := Page.RunModal(Page::"PLR C NotEditableFreeze pi", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_NotEditableFreeze_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure LNotEditableFreezeInsertNotAllowed(var P: TestPage "PLR C NotEditableFreeze pi")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('EFreezeNotEditablePlainPage')]
    procedure EmptyTable_FreezeNotEditable_PlainPage()
    var
        Row: Record "PLR Row";
    begin
        Row.DeleteAll();
        Commit();
        Clear(Row);
        Got := '';
        A := Page.RunModal(Page::"PLR C FreezeNotEditable pl", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_FreezeNotEditable_PlainPage');
    end;

    [ModalPageHandler]
    procedure EFreezeNotEditablePlainPage(var P: TestPage "PLR C FreezeNotEditable pl")
    begin
        if TryOkFreezeNotEditablePlainPage(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkFreezeNotEditablePlainPage(var P: TestPage "PLR C FreezeNotEditable pl")
    var
        B: Boolean;
    begin
        B := P.OK().Enabled();
    end;

    [Test]
    [HandlerFunctions('LFreezeNotEditablePlainPage')]
    procedure CancelRowLeftFilter_FreezeNotEditable_PlainPage()
    var
        Row: Record "PLR Row";
    begin
        Seed(Row);
        A := Page.RunModal(Page::"PLR C FreezeNotEditable pl", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_FreezeNotEditable_PlainPage');
    end;

    [ModalPageHandler]
    procedure LFreezeNotEditablePlainPage(var P: TestPage "PLR C FreezeNotEditable pl")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('EFreezeNotEditablePageNotEditable')]
    procedure EmptyTable_FreezeNotEditable_PageNotEditable()
    var
        Row: Record "PLR Row";
    begin
        Row.DeleteAll();
        Commit();
        Clear(Row);
        Got := '';
        A := Page.RunModal(Page::"PLR C FreezeNotEditable pe", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_FreezeNotEditable_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure EFreezeNotEditablePageNotEditable(var P: TestPage "PLR C FreezeNotEditable pe")
    begin
        if TryOkFreezeNotEditablePageNotEditable(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkFreezeNotEditablePageNotEditable(var P: TestPage "PLR C FreezeNotEditable pe")
    var
        B: Boolean;
    begin
        B := P.OK().Enabled();
    end;

    [Test]
    [HandlerFunctions('LFreezeNotEditablePageNotEditable')]
    procedure CancelRowLeftFilter_FreezeNotEditable_PageNotEditable()
    var
        Row: Record "PLR Row";
    begin
        Seed(Row);
        A := Page.RunModal(Page::"PLR C FreezeNotEditable pe", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_FreezeNotEditable_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure LFreezeNotEditablePageNotEditable(var P: TestPage "PLR C FreezeNotEditable pe")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('EFreezeNotEditableInsertNotAllowed')]
    procedure EmptyTable_FreezeNotEditable_InsertNotAllowed()
    var
        Row: Record "PLR Row";
    begin
        Row.DeleteAll();
        Commit();
        Clear(Row);
        Got := '';
        A := Page.RunModal(Page::"PLR C FreezeNotEditable pi", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_FreezeNotEditable_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure EFreezeNotEditableInsertNotAllowed(var P: TestPage "PLR C FreezeNotEditable pi")
    begin
        if TryOkFreezeNotEditableInsertNotAllowed(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkFreezeNotEditableInsertNotAllowed(var P: TestPage "PLR C FreezeNotEditable pi")
    var
        B: Boolean;
    begin
        B := P.OK().Enabled();
    end;

    [Test]
    [HandlerFunctions('LFreezeNotEditableInsertNotAllowed')]
    procedure CancelRowLeftFilter_FreezeNotEditable_InsertNotAllowed()
    var
        Row: Record "PLR Row";
    begin
        Seed(Row);
        A := Page.RunModal(Page::"PLR C FreezeNotEditable pi", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_FreezeNotEditable_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure LFreezeNotEditableInsertNotAllowed(var P: TestPage "PLR C FreezeNotEditable pi")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('ENotEditableTreePlainPage')]
    procedure EmptyTable_NotEditableTree_PlainPage()
    var
        Row: Record "PLR Row";
    begin
        Row.DeleteAll();
        Commit();
        Clear(Row);
        Got := '';
        A := Page.RunModal(Page::"PLR C NotEditableTree pl", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_NotEditableTree_PlainPage');
    end;

    [ModalPageHandler]
    procedure ENotEditableTreePlainPage(var P: TestPage "PLR C NotEditableTree pl")
    begin
        if TryOkNotEditableTreePlainPage(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkNotEditableTreePlainPage(var P: TestPage "PLR C NotEditableTree pl")
    var
        B: Boolean;
    begin
        B := P.OK().Enabled();
    end;

    [Test]
    [HandlerFunctions('LNotEditableTreePlainPage')]
    procedure CancelRowLeftFilter_NotEditableTree_PlainPage()
    var
        Row: Record "PLR Row";
    begin
        Seed(Row);
        A := Page.RunModal(Page::"PLR C NotEditableTree pl", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_NotEditableTree_PlainPage');
    end;

    [ModalPageHandler]
    procedure LNotEditableTreePlainPage(var P: TestPage "PLR C NotEditableTree pl")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('ENotEditableTreePageNotEditable')]
    procedure EmptyTable_NotEditableTree_PageNotEditable()
    var
        Row: Record "PLR Row";
    begin
        Row.DeleteAll();
        Commit();
        Clear(Row);
        Got := '';
        A := Page.RunModal(Page::"PLR C NotEditableTree pe", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_NotEditableTree_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure ENotEditableTreePageNotEditable(var P: TestPage "PLR C NotEditableTree pe")
    begin
        if TryOkNotEditableTreePageNotEditable(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkNotEditableTreePageNotEditable(var P: TestPage "PLR C NotEditableTree pe")
    var
        B: Boolean;
    begin
        B := P.OK().Enabled();
    end;

    [Test]
    [HandlerFunctions('LNotEditableTreePageNotEditable')]
    procedure CancelRowLeftFilter_NotEditableTree_PageNotEditable()
    var
        Row: Record "PLR Row";
    begin
        Seed(Row);
        A := Page.RunModal(Page::"PLR C NotEditableTree pe", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_NotEditableTree_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure LNotEditableTreePageNotEditable(var P: TestPage "PLR C NotEditableTree pe")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('ENotEditableTreeInsertNotAllowed')]
    procedure EmptyTable_NotEditableTree_InsertNotAllowed()
    var
        Row: Record "PLR Row";
    begin
        Row.DeleteAll();
        Commit();
        Clear(Row);
        Got := '';
        A := Page.RunModal(Page::"PLR C NotEditableTree pi", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_NotEditableTree_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure ENotEditableTreeInsertNotAllowed(var P: TestPage "PLR C NotEditableTree pi")
    begin
        if TryOkNotEditableTreeInsertNotAllowed(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkNotEditableTreeInsertNotAllowed(var P: TestPage "PLR C NotEditableTree pi")
    var
        B: Boolean;
    begin
        B := P.OK().Enabled();
    end;

    [Test]
    [HandlerFunctions('LNotEditableTreeInsertNotAllowed')]
    procedure CancelRowLeftFilter_NotEditableTree_InsertNotAllowed()
    var
        Row: Record "PLR Row";
    begin
        Seed(Row);
        A := Page.RunModal(Page::"PLR C NotEditableTree pi", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_NotEditableTree_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure LNotEditableTreeInsertNotAllowed(var P: TestPage "PLR C NotEditableTree pi")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('ETreeNotEditablePlainPage')]
    procedure EmptyTable_TreeNotEditable_PlainPage()
    var
        Row: Record "PLR Row";
    begin
        Row.DeleteAll();
        Commit();
        Clear(Row);
        Got := '';
        A := Page.RunModal(Page::"PLR C TreeNotEditable pl", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_TreeNotEditable_PlainPage');
    end;

    [ModalPageHandler]
    procedure ETreeNotEditablePlainPage(var P: TestPage "PLR C TreeNotEditable pl")
    begin
        if TryOkTreeNotEditablePlainPage(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkTreeNotEditablePlainPage(var P: TestPage "PLR C TreeNotEditable pl")
    var
        B: Boolean;
    begin
        B := P.OK().Enabled();
    end;

    [Test]
    [HandlerFunctions('LTreeNotEditablePlainPage')]
    procedure CancelRowLeftFilter_TreeNotEditable_PlainPage()
    var
        Row: Record "PLR Row";
    begin
        Seed(Row);
        A := Page.RunModal(Page::"PLR C TreeNotEditable pl", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_TreeNotEditable_PlainPage');
    end;

    [ModalPageHandler]
    procedure LTreeNotEditablePlainPage(var P: TestPage "PLR C TreeNotEditable pl")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('ETreeNotEditablePageNotEditable')]
    procedure EmptyTable_TreeNotEditable_PageNotEditable()
    var
        Row: Record "PLR Row";
    begin
        Row.DeleteAll();
        Commit();
        Clear(Row);
        Got := '';
        A := Page.RunModal(Page::"PLR C TreeNotEditable pe", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_TreeNotEditable_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure ETreeNotEditablePageNotEditable(var P: TestPage "PLR C TreeNotEditable pe")
    begin
        if TryOkTreeNotEditablePageNotEditable(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkTreeNotEditablePageNotEditable(var P: TestPage "PLR C TreeNotEditable pe")
    var
        B: Boolean;
    begin
        B := P.OK().Enabled();
    end;

    [Test]
    [HandlerFunctions('LTreeNotEditablePageNotEditable')]
    procedure CancelRowLeftFilter_TreeNotEditable_PageNotEditable()
    var
        Row: Record "PLR Row";
    begin
        Seed(Row);
        A := Page.RunModal(Page::"PLR C TreeNotEditable pe", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_TreeNotEditable_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure LTreeNotEditablePageNotEditable(var P: TestPage "PLR C TreeNotEditable pe")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('ETreeNotEditableInsertNotAllowed')]
    procedure EmptyTable_TreeNotEditable_InsertNotAllowed()
    var
        Row: Record "PLR Row";
    begin
        Row.DeleteAll();
        Commit();
        Clear(Row);
        Got := '';
        A := Page.RunModal(Page::"PLR C TreeNotEditable pi", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_TreeNotEditable_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure ETreeNotEditableInsertNotAllowed(var P: TestPage "PLR C TreeNotEditable pi")
    begin
        if TryOkTreeNotEditableInsertNotAllowed(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkTreeNotEditableInsertNotAllowed(var P: TestPage "PLR C TreeNotEditable pi")
    var
        B: Boolean;
    begin
        B := P.OK().Enabled();
    end;

    [Test]
    [HandlerFunctions('LTreeNotEditableInsertNotAllowed')]
    procedure CancelRowLeftFilter_TreeNotEditable_InsertNotAllowed()
    var
        Row: Record "PLR Row";
    begin
        Seed(Row);
        A := Page.RunModal(Page::"PLR C TreeNotEditable pi", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_TreeNotEditable_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure LTreeNotEditableInsertNotAllowed(var P: TestPage "PLR C TreeNotEditable pi")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('EFreezePlainPage')]
    procedure EmptyTable_Freeze_PlainPage()
    var
        Row: Record "PLR Row";
    begin
        Row.DeleteAll();
        Commit();
        Clear(Row);
        Got := '';
        A := Page.RunModal(Page::"PLR C Freeze pl", Row);
        Assert.AreEqual('ok=yes;a=LookupOK;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_Freeze_PlainPage');
    end;

    [ModalPageHandler]
    procedure EFreezePlainPage(var P: TestPage "PLR C Freeze pl")
    begin
        if TryOkFreezePlainPage(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkFreezePlainPage(var P: TestPage "PLR C Freeze pl")
    var
        B: Boolean;
    begin
        B := P.OK().Enabled();
    end;

    [Test]
    [HandlerFunctions('LFreezePlainPage')]
    procedure CancelRowLeftFilter_Freeze_PlainPage()
    var
        Row: Record "PLR Row";
    begin
        Seed(Row);
        A := Page.RunModal(Page::"PLR C Freeze pl", Row);
        Assert.AreEqual('a=LookupCancel;rec=//', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_Freeze_PlainPage');
    end;

    [ModalPageHandler]
    procedure LFreezePlainPage(var P: TestPage "PLR C Freeze pl")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('EFreezePageNotEditable')]
    procedure EmptyTable_Freeze_PageNotEditable()
    var
        Row: Record "PLR Row";
    begin
        Row.DeleteAll();
        Commit();
        Clear(Row);
        Got := '';
        A := Page.RunModal(Page::"PLR C Freeze pe", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_Freeze_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure EFreezePageNotEditable(var P: TestPage "PLR C Freeze pe")
    begin
        if TryOkFreezePageNotEditable(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkFreezePageNotEditable(var P: TestPage "PLR C Freeze pe")
    var
        B: Boolean;
    begin
        B := P.OK().Enabled();
    end;

    [Test]
    [HandlerFunctions('LFreezePageNotEditable')]
    procedure CancelRowLeftFilter_Freeze_PageNotEditable()
    var
        Row: Record "PLR Row";
    begin
        Seed(Row);
        A := Page.RunModal(Page::"PLR C Freeze pe", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_Freeze_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure LFreezePageNotEditable(var P: TestPage "PLR C Freeze pe")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('EFreezeInsertNotAllowed')]
    procedure EmptyTable_Freeze_InsertNotAllowed()
    var
        Row: Record "PLR Row";
    begin
        Row.DeleteAll();
        Commit();
        Clear(Row);
        Got := '';
        A := Page.RunModal(Page::"PLR C Freeze pi", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_Freeze_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure EFreezeInsertNotAllowed(var P: TestPage "PLR C Freeze pi")
    begin
        if TryOkFreezeInsertNotAllowed(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkFreezeInsertNotAllowed(var P: TestPage "PLR C Freeze pi")
    var
        B: Boolean;
    begin
        B := P.OK().Enabled();
    end;

    [Test]
    [HandlerFunctions('LFreezeInsertNotAllowed')]
    procedure CancelRowLeftFilter_Freeze_InsertNotAllowed()
    var
        Row: Record "PLR Row";
    begin
        Seed(Row);
        A := Page.RunModal(Page::"PLR C Freeze pi", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_Freeze_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure LFreezeInsertNotAllowed(var P: TestPage "PLR C Freeze pi")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('ETreePlainPage')]
    procedure EmptyTable_Tree_PlainPage()
    var
        Row: Record "PLR Row";
    begin
        Row.DeleteAll();
        Commit();
        Clear(Row);
        Got := '';
        A := Page.RunModal(Page::"PLR C Tree pl", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_Tree_PlainPage');
    end;

    [ModalPageHandler]
    procedure ETreePlainPage(var P: TestPage "PLR C Tree pl")
    begin
        if TryOkTreePlainPage(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkTreePlainPage(var P: TestPage "PLR C Tree pl")
    var
        B: Boolean;
    begin
        B := P.OK().Enabled();
    end;

    [Test]
    [HandlerFunctions('LTreePlainPage')]
    procedure CancelRowLeftFilter_Tree_PlainPage()
    var
        Row: Record "PLR Row";
    begin
        Seed(Row);
        A := Page.RunModal(Page::"PLR C Tree pl", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_Tree_PlainPage');
    end;

    [ModalPageHandler]
    procedure LTreePlainPage(var P: TestPage "PLR C Tree pl")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('ETreePageNotEditable')]
    procedure EmptyTable_Tree_PageNotEditable()
    var
        Row: Record "PLR Row";
    begin
        Row.DeleteAll();
        Commit();
        Clear(Row);
        Got := '';
        A := Page.RunModal(Page::"PLR C Tree pe", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_Tree_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure ETreePageNotEditable(var P: TestPage "PLR C Tree pe")
    begin
        if TryOkTreePageNotEditable(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkTreePageNotEditable(var P: TestPage "PLR C Tree pe")
    var
        B: Boolean;
    begin
        B := P.OK().Enabled();
    end;

    [Test]
    [HandlerFunctions('LTreePageNotEditable')]
    procedure CancelRowLeftFilter_Tree_PageNotEditable()
    var
        Row: Record "PLR Row";
    begin
        Seed(Row);
        A := Page.RunModal(Page::"PLR C Tree pe", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_Tree_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure LTreePageNotEditable(var P: TestPage "PLR C Tree pe")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('ETreeInsertNotAllowed')]
    procedure EmptyTable_Tree_InsertNotAllowed()
    var
        Row: Record "PLR Row";
    begin
        Row.DeleteAll();
        Commit();
        Clear(Row);
        Got := '';
        A := Page.RunModal(Page::"PLR C Tree pi", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_Tree_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure ETreeInsertNotAllowed(var P: TestPage "PLR C Tree pi")
    begin
        if TryOkTreeInsertNotAllowed(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkTreeInsertNotAllowed(var P: TestPage "PLR C Tree pi")
    var
        B: Boolean;
    begin
        B := P.OK().Enabled();
    end;

    [Test]
    [HandlerFunctions('LTreeInsertNotAllowed')]
    procedure CancelRowLeftFilter_Tree_InsertNotAllowed()
    var
        Row: Record "PLR Row";
    begin
        Seed(Row);
        A := Page.RunModal(Page::"PLR C Tree pi", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_Tree_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure LTreeInsertNotAllowed(var P: TestPage "PLR C Tree pi")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('ENotEditablePlainPage')]
    procedure EmptyTable_NotEditable_PlainPage()
    var
        Row: Record "PLR Row";
    begin
        Row.DeleteAll();
        Commit();
        Clear(Row);
        Got := '';
        A := Page.RunModal(Page::"PLR C NotEditable pl", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_NotEditable_PlainPage');
    end;

    [ModalPageHandler]
    procedure ENotEditablePlainPage(var P: TestPage "PLR C NotEditable pl")
    begin
        if TryOkNotEditablePlainPage(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkNotEditablePlainPage(var P: TestPage "PLR C NotEditable pl")
    var
        B: Boolean;
    begin
        B := P.OK().Enabled();
    end;

    [Test]
    [HandlerFunctions('LNotEditablePlainPage')]
    procedure CancelRowLeftFilter_NotEditable_PlainPage()
    var
        Row: Record "PLR Row";
    begin
        Seed(Row);
        A := Page.RunModal(Page::"PLR C NotEditable pl", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_NotEditable_PlainPage');
    end;

    [ModalPageHandler]
    procedure LNotEditablePlainPage(var P: TestPage "PLR C NotEditable pl")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('ENotEditablePageNotEditable')]
    procedure EmptyTable_NotEditable_PageNotEditable()
    var
        Row: Record "PLR Row";
    begin
        Row.DeleteAll();
        Commit();
        Clear(Row);
        Got := '';
        A := Page.RunModal(Page::"PLR C NotEditable pe", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_NotEditable_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure ENotEditablePageNotEditable(var P: TestPage "PLR C NotEditable pe")
    begin
        if TryOkNotEditablePageNotEditable(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkNotEditablePageNotEditable(var P: TestPage "PLR C NotEditable pe")
    var
        B: Boolean;
    begin
        B := P.OK().Enabled();
    end;

    [Test]
    [HandlerFunctions('LNotEditablePageNotEditable')]
    procedure CancelRowLeftFilter_NotEditable_PageNotEditable()
    var
        Row: Record "PLR Row";
    begin
        Seed(Row);
        A := Page.RunModal(Page::"PLR C NotEditable pe", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_NotEditable_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure LNotEditablePageNotEditable(var P: TestPage "PLR C NotEditable pe")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('ENotEditableInsertNotAllowed')]
    procedure EmptyTable_NotEditable_InsertNotAllowed()
    var
        Row: Record "PLR Row";
    begin
        Row.DeleteAll();
        Commit();
        Clear(Row);
        Got := '';
        A := Page.RunModal(Page::"PLR C NotEditable pi", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_NotEditable_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure ENotEditableInsertNotAllowed(var P: TestPage "PLR C NotEditable pi")
    begin
        if TryOkNotEditableInsertNotAllowed(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkNotEditableInsertNotAllowed(var P: TestPage "PLR C NotEditable pi")
    var
        B: Boolean;
    begin
        B := P.OK().Enabled();
    end;

    [Test]
    [HandlerFunctions('LNotEditableInsertNotAllowed')]
    procedure CancelRowLeftFilter_NotEditable_InsertNotAllowed()
    var
        Row: Record "PLR Row";
    begin
        Seed(Row);
        A := Page.RunModal(Page::"PLR C NotEditable pi", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_NotEditable_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure LNotEditableInsertNotAllowed(var P: TestPage "PLR C NotEditable pi")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;
}
