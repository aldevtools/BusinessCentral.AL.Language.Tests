// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-freezecolumn-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: table "PLR Row" of LookupRepeaterPropsCommon.al, own pages and test codeunit, Library Assert.
// Probe (values observed on BC 28.5 on 2026-12-25; not observed on BC 27 or 29). Area: what a repeater with Editable = false, FreezeColumn or IndentationColumn with ShowAsTree does on a modal page with PageType ListPlus.
// Cells: repeater properties NotEditableFreeze, FreezeNotEditable, NotEditableTree, TreeNotEditable (both properties, in that
//   order), Freeze, Tree, NotEditable. Page: PlainPage, PageNotEditable (Editable = false), InsertNotAllowed.
//   EmptyTable: whether P.OK().Enabled() raises (ok=no) on an empty table, the returned Action, the record as Code/Name/Grp.
//   CancelRowLeftFilter: the caller filters Grp = C and holds Name 'caller'; the handler moves row A to Grp X and invokes
//   Cancel. Expected: the returned Action and the record.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

page 77103 "PLR P NotEditableFreeze pl"
{
    PageType = ListPlus;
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

page 77104 "PLR P NotEditableFreeze pe"
{
    PageType = ListPlus;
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

page 77105 "PLR P NotEditableFreeze pi"
{
    PageType = ListPlus;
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

page 77106 "PLR P FreezeNotEditable pl"
{
    PageType = ListPlus;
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

page 77107 "PLR P FreezeNotEditable pe"
{
    PageType = ListPlus;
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

page 77108 "PLR P FreezeNotEditable pi"
{
    PageType = ListPlus;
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

page 77109 "PLR P NotEditableTree pl"
{
    PageType = ListPlus;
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

page 77110 "PLR P NotEditableTree pe"
{
    PageType = ListPlus;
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

page 77111 "PLR P NotEditableTree pi"
{
    PageType = ListPlus;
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

page 77112 "PLR P TreeNotEditable pl"
{
    PageType = ListPlus;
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

page 77113 "PLR P TreeNotEditable pe"
{
    PageType = ListPlus;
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

page 77114 "PLR P TreeNotEditable pi"
{
    PageType = ListPlus;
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

page 77115 "PLR P Freeze pl"
{
    PageType = ListPlus;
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

page 77116 "PLR P Freeze pe"
{
    PageType = ListPlus;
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

page 77117 "PLR P Freeze pi"
{
    PageType = ListPlus;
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

page 77118 "PLR P Tree pl"
{
    PageType = ListPlus;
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

page 77119 "PLR P Tree pe"
{
    PageType = ListPlus;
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

page 77120 "PLR P Tree pi"
{
    PageType = ListPlus;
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

page 77121 "PLR P NotEditable pl"
{
    PageType = ListPlus;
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

page 77122 "PLR P NotEditable pe"
{
    PageType = ListPlus;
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

page 77123 "PLR P NotEditable pi"
{
    PageType = ListPlus;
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

codeunit 76645 "PLR Repeater Props P"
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
        A := Page.RunModal(Page::"PLR P NotEditableFreeze pl", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_NotEditableFreeze_PlainPage');
    end;

    [ModalPageHandler]
    procedure ENotEditableFreezePlainPage(var P: TestPage "PLR P NotEditableFreeze pl")
    begin
        if TryOkNotEditableFreezePlainPage(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkNotEditableFreezePlainPage(var P: TestPage "PLR P NotEditableFreeze pl")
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
        A := Page.RunModal(Page::"PLR P NotEditableFreeze pl", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_NotEditableFreeze_PlainPage');
    end;

    [ModalPageHandler]
    procedure LNotEditableFreezePlainPage(var P: TestPage "PLR P NotEditableFreeze pl")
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
        A := Page.RunModal(Page::"PLR P NotEditableFreeze pe", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_NotEditableFreeze_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure ENotEditableFreezePageNotEditable(var P: TestPage "PLR P NotEditableFreeze pe")
    begin
        if TryOkNotEditableFreezePageNotEditable(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkNotEditableFreezePageNotEditable(var P: TestPage "PLR P NotEditableFreeze pe")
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
        A := Page.RunModal(Page::"PLR P NotEditableFreeze pe", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_NotEditableFreeze_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure LNotEditableFreezePageNotEditable(var P: TestPage "PLR P NotEditableFreeze pe")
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
        A := Page.RunModal(Page::"PLR P NotEditableFreeze pi", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_NotEditableFreeze_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure ENotEditableFreezeInsertNotAllowed(var P: TestPage "PLR P NotEditableFreeze pi")
    begin
        if TryOkNotEditableFreezeInsertNotAllowed(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkNotEditableFreezeInsertNotAllowed(var P: TestPage "PLR P NotEditableFreeze pi")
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
        A := Page.RunModal(Page::"PLR P NotEditableFreeze pi", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_NotEditableFreeze_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure LNotEditableFreezeInsertNotAllowed(var P: TestPage "PLR P NotEditableFreeze pi")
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
        A := Page.RunModal(Page::"PLR P FreezeNotEditable pl", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_FreezeNotEditable_PlainPage');
    end;

    [ModalPageHandler]
    procedure EFreezeNotEditablePlainPage(var P: TestPage "PLR P FreezeNotEditable pl")
    begin
        if TryOkFreezeNotEditablePlainPage(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkFreezeNotEditablePlainPage(var P: TestPage "PLR P FreezeNotEditable pl")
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
        A := Page.RunModal(Page::"PLR P FreezeNotEditable pl", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_FreezeNotEditable_PlainPage');
    end;

    [ModalPageHandler]
    procedure LFreezeNotEditablePlainPage(var P: TestPage "PLR P FreezeNotEditable pl")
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
        A := Page.RunModal(Page::"PLR P FreezeNotEditable pe", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_FreezeNotEditable_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure EFreezeNotEditablePageNotEditable(var P: TestPage "PLR P FreezeNotEditable pe")
    begin
        if TryOkFreezeNotEditablePageNotEditable(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkFreezeNotEditablePageNotEditable(var P: TestPage "PLR P FreezeNotEditable pe")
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
        A := Page.RunModal(Page::"PLR P FreezeNotEditable pe", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_FreezeNotEditable_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure LFreezeNotEditablePageNotEditable(var P: TestPage "PLR P FreezeNotEditable pe")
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
        A := Page.RunModal(Page::"PLR P FreezeNotEditable pi", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_FreezeNotEditable_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure EFreezeNotEditableInsertNotAllowed(var P: TestPage "PLR P FreezeNotEditable pi")
    begin
        if TryOkFreezeNotEditableInsertNotAllowed(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkFreezeNotEditableInsertNotAllowed(var P: TestPage "PLR P FreezeNotEditable pi")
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
        A := Page.RunModal(Page::"PLR P FreezeNotEditable pi", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_FreezeNotEditable_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure LFreezeNotEditableInsertNotAllowed(var P: TestPage "PLR P FreezeNotEditable pi")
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
        A := Page.RunModal(Page::"PLR P NotEditableTree pl", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_NotEditableTree_PlainPage');
    end;

    [ModalPageHandler]
    procedure ENotEditableTreePlainPage(var P: TestPage "PLR P NotEditableTree pl")
    begin
        if TryOkNotEditableTreePlainPage(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkNotEditableTreePlainPage(var P: TestPage "PLR P NotEditableTree pl")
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
        A := Page.RunModal(Page::"PLR P NotEditableTree pl", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_NotEditableTree_PlainPage');
    end;

    [ModalPageHandler]
    procedure LNotEditableTreePlainPage(var P: TestPage "PLR P NotEditableTree pl")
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
        A := Page.RunModal(Page::"PLR P NotEditableTree pe", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_NotEditableTree_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure ENotEditableTreePageNotEditable(var P: TestPage "PLR P NotEditableTree pe")
    begin
        if TryOkNotEditableTreePageNotEditable(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkNotEditableTreePageNotEditable(var P: TestPage "PLR P NotEditableTree pe")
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
        A := Page.RunModal(Page::"PLR P NotEditableTree pe", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_NotEditableTree_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure LNotEditableTreePageNotEditable(var P: TestPage "PLR P NotEditableTree pe")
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
        A := Page.RunModal(Page::"PLR P NotEditableTree pi", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_NotEditableTree_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure ENotEditableTreeInsertNotAllowed(var P: TestPage "PLR P NotEditableTree pi")
    begin
        if TryOkNotEditableTreeInsertNotAllowed(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkNotEditableTreeInsertNotAllowed(var P: TestPage "PLR P NotEditableTree pi")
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
        A := Page.RunModal(Page::"PLR P NotEditableTree pi", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_NotEditableTree_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure LNotEditableTreeInsertNotAllowed(var P: TestPage "PLR P NotEditableTree pi")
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
        A := Page.RunModal(Page::"PLR P TreeNotEditable pl", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_TreeNotEditable_PlainPage');
    end;

    [ModalPageHandler]
    procedure ETreeNotEditablePlainPage(var P: TestPage "PLR P TreeNotEditable pl")
    begin
        if TryOkTreeNotEditablePlainPage(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkTreeNotEditablePlainPage(var P: TestPage "PLR P TreeNotEditable pl")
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
        A := Page.RunModal(Page::"PLR P TreeNotEditable pl", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_TreeNotEditable_PlainPage');
    end;

    [ModalPageHandler]
    procedure LTreeNotEditablePlainPage(var P: TestPage "PLR P TreeNotEditable pl")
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
        A := Page.RunModal(Page::"PLR P TreeNotEditable pe", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_TreeNotEditable_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure ETreeNotEditablePageNotEditable(var P: TestPage "PLR P TreeNotEditable pe")
    begin
        if TryOkTreeNotEditablePageNotEditable(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkTreeNotEditablePageNotEditable(var P: TestPage "PLR P TreeNotEditable pe")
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
        A := Page.RunModal(Page::"PLR P TreeNotEditable pe", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_TreeNotEditable_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure LTreeNotEditablePageNotEditable(var P: TestPage "PLR P TreeNotEditable pe")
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
        A := Page.RunModal(Page::"PLR P TreeNotEditable pi", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_TreeNotEditable_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure ETreeNotEditableInsertNotAllowed(var P: TestPage "PLR P TreeNotEditable pi")
    begin
        if TryOkTreeNotEditableInsertNotAllowed(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkTreeNotEditableInsertNotAllowed(var P: TestPage "PLR P TreeNotEditable pi")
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
        A := Page.RunModal(Page::"PLR P TreeNotEditable pi", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_TreeNotEditable_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure LTreeNotEditableInsertNotAllowed(var P: TestPage "PLR P TreeNotEditable pi")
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
        A := Page.RunModal(Page::"PLR P Freeze pl", Row);
        Assert.AreEqual('ok=yes;a=LookupOK;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_Freeze_PlainPage');
    end;

    [ModalPageHandler]
    procedure EFreezePlainPage(var P: TestPage "PLR P Freeze pl")
    begin
        if TryOkFreezePlainPage(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkFreezePlainPage(var P: TestPage "PLR P Freeze pl")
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
        A := Page.RunModal(Page::"PLR P Freeze pl", Row);
        Assert.AreEqual('a=LookupCancel;rec=//', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_Freeze_PlainPage');
    end;

    [ModalPageHandler]
    procedure LFreezePlainPage(var P: TestPage "PLR P Freeze pl")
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
        A := Page.RunModal(Page::"PLR P Freeze pe", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_Freeze_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure EFreezePageNotEditable(var P: TestPage "PLR P Freeze pe")
    begin
        if TryOkFreezePageNotEditable(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkFreezePageNotEditable(var P: TestPage "PLR P Freeze pe")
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
        A := Page.RunModal(Page::"PLR P Freeze pe", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_Freeze_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure LFreezePageNotEditable(var P: TestPage "PLR P Freeze pe")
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
        A := Page.RunModal(Page::"PLR P Freeze pi", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_Freeze_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure EFreezeInsertNotAllowed(var P: TestPage "PLR P Freeze pi")
    begin
        if TryOkFreezeInsertNotAllowed(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkFreezeInsertNotAllowed(var P: TestPage "PLR P Freeze pi")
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
        A := Page.RunModal(Page::"PLR P Freeze pi", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_Freeze_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure LFreezeInsertNotAllowed(var P: TestPage "PLR P Freeze pi")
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
        A := Page.RunModal(Page::"PLR P Tree pl", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_Tree_PlainPage');
    end;

    [ModalPageHandler]
    procedure ETreePlainPage(var P: TestPage "PLR P Tree pl")
    begin
        if TryOkTreePlainPage(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkTreePlainPage(var P: TestPage "PLR P Tree pl")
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
        A := Page.RunModal(Page::"PLR P Tree pl", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_Tree_PlainPage');
    end;

    [ModalPageHandler]
    procedure LTreePlainPage(var P: TestPage "PLR P Tree pl")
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
        A := Page.RunModal(Page::"PLR P Tree pe", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_Tree_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure ETreePageNotEditable(var P: TestPage "PLR P Tree pe")
    begin
        if TryOkTreePageNotEditable(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkTreePageNotEditable(var P: TestPage "PLR P Tree pe")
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
        A := Page.RunModal(Page::"PLR P Tree pe", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_Tree_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure LTreePageNotEditable(var P: TestPage "PLR P Tree pe")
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
        A := Page.RunModal(Page::"PLR P Tree pi", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_Tree_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure ETreeInsertNotAllowed(var P: TestPage "PLR P Tree pi")
    begin
        if TryOkTreeInsertNotAllowed(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkTreeInsertNotAllowed(var P: TestPage "PLR P Tree pi")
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
        A := Page.RunModal(Page::"PLR P Tree pi", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_Tree_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure LTreeInsertNotAllowed(var P: TestPage "PLR P Tree pi")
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
        A := Page.RunModal(Page::"PLR P NotEditable pl", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_NotEditable_PlainPage');
    end;

    [ModalPageHandler]
    procedure ENotEditablePlainPage(var P: TestPage "PLR P NotEditable pl")
    begin
        if TryOkNotEditablePlainPage(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkNotEditablePlainPage(var P: TestPage "PLR P NotEditable pl")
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
        A := Page.RunModal(Page::"PLR P NotEditable pl", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_NotEditable_PlainPage');
    end;

    [ModalPageHandler]
    procedure LNotEditablePlainPage(var P: TestPage "PLR P NotEditable pl")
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
        A := Page.RunModal(Page::"PLR P NotEditable pe", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_NotEditable_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure ENotEditablePageNotEditable(var P: TestPage "PLR P NotEditable pe")
    begin
        if TryOkNotEditablePageNotEditable(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkNotEditablePageNotEditable(var P: TestPage "PLR P NotEditable pe")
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
        A := Page.RunModal(Page::"PLR P NotEditable pe", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_NotEditable_PageNotEditable');
    end;

    [ModalPageHandler]
    procedure LNotEditablePageNotEditable(var P: TestPage "PLR P NotEditable pe")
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
        A := Page.RunModal(Page::"PLR P NotEditable pi", Row);
        Assert.AreEqual('ok=no;a=LookupCancel;rec=//', StrSubstNo('%1a=%2;rec=%3', Got, A, Show(Row)), 'EmptyTable_NotEditable_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure ENotEditableInsertNotAllowed(var P: TestPage "PLR P NotEditable pi")
    begin
        if TryOkNotEditableInsertNotAllowed(P) then begin
            Got := 'ok=yes;';
            P.OK().Invoke();
        end else
            Got := 'ok=no;';
    end;

    [TryFunction]
    local procedure TryOkNotEditableInsertNotAllowed(var P: TestPage "PLR P NotEditable pi")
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
        A := Page.RunModal(Page::"PLR P NotEditable pi", Row);
        Assert.AreEqual('a=LookupCancel;rec=A/stored/X', StrSubstNo('a=%1;rec=%2', A, Show(Row)), 'CancelRowLeftFilter_NotEditable_InsertNotAllowed');
    end;

    [ModalPageHandler]
    procedure LNotEditableInsertNotAllowed(var P: TestPage "PLR P NotEditable pi")
    begin
        LeaveView();
        P.Cancel().Invoke();
    end;
}
