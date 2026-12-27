// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Objects of the ListHeaderFilterNewLine{TypedLine,TwoCalls,LeavingRows,SecondSave}Tests.al files, beside "NLA Row", "NLA Log" (...ActionObjects.al)
//   and "NLA Write" (...ReviewObjects.al).
// Measured on BC 27.5, 28.5 and 29.0.
// BC versions: 27-29

// local object: a List under test; its triggers and actions are what is measured
page 92300 "NLA M AT0"
{
    PageType = List;
    SourceTable = "NLA Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ASave)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.XRow('R', Rec."No.", xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.XRow('C', Rec."No.", xRec."No.");
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92301 "NLA M AWn"
{
    PageType = List;
    SourceTable = "NLA Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ASave)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.XRow('R', Rec."No.", xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.XRow('C', Rec."No.", xRec."No.");
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('W');
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92302 "NLA M AWr"
{
    PageType = List;
    SourceTable = "NLA Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ASave)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.XRow('R', Rec."No.", xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.XRow('C', Rec."No.", xRec."No.");
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('W_' + Rec."No." + '.' + Format(Rec.Batch));
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92303 "NLA M AWx"
{
    PageType = List;
    SourceTable = "NLA Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ASave)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.XRow('R', Rec."No.", xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.XRow('C', Rec."No.", xRec."No.");
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('W_x' + xRec."No." + '.' + Format(xRec.Batch));
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92304 "NLA M B"
{
    PageType = List;
    SourceTable = "NLA Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AoSSS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSSF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSST)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSSA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSSK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSSC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSFS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSFF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSFT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSFA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSFK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSFC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSTS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(true);
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSTF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(true);
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSTT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(true);
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSTA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSTK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(true);
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSTC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(true);
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSAF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSAT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSAA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSAK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSAC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSKS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec."No." := '';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSKF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec."No." := '';
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSKT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec."No." := '';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSKA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec."No." := '';
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSKK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec."No." := '';
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSKC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec."No." := '';
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTSS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTSF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTST)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.SaveRecord();
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTSA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTSK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.SaveRecord();
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTSC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTFS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(false);
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTFF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(false);
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTFT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(false);
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTFA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(false);
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTFK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(false);
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTFC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTTS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(true);
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTTF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(true);
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTTT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(true);
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTTA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTTK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(true);
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTTC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(true);
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTAF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTAT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTAA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTAK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTAC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTKS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec."No." := '';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTKF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec."No." := '';
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTKT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec."No." := '';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTKA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec."No." := '';
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTKK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec."No." := '';
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTKC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec."No." := '';
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92305 "NLA M BN"
{
    PageType = List;
    SourceTable = "NLA Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AoSSS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSSF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSST)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSSA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSSK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSSC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSFS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSFF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSFT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSFA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSFK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSFC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSTS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(true);
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSTF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(true);
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSTT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(true);
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSTA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSTK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(true);
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSTC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(true);
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSAF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSAT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSAA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSAK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSAC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSKS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec."No." := '';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSKF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec."No." := '';
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSKT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec."No." := '';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSKA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec."No." := '';
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSKK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec."No." := '';
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSKC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec."No." := '';
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTSS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTSF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTST)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.SaveRecord();
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTSA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTSK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.SaveRecord();
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTSC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTFS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(false);
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTFF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(false);
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTFT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(false);
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTFA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(false);
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTFK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(false);
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTFC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTTS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(true);
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTTF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(true);
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTTT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(true);
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTTA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTTK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(true);
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTTC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(true);
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTAF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTAT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTAA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTAK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTAC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTKS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec."No." := '';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTKF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec."No." := '';
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTKT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec."No." := '';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTKA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec."No." := '';
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTKK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec."No." := '';
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTKC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec."No." := '';
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Rec.Note := 'new';
        Rec.Kind := 4;
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + Format(xRec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92306 "NLA M BQ"
{
    PageType = List;
    SourceTable = "NLA Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AoSSC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSFC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSTC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(true);
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSAC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSKC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec."No." := '';
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTSC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTFC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTTC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(true);
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTAC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTKC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec."No." := '';
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Rec.Note := 'new';
        Rec.Kind := 4;
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + Format(xRec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q_' + Rec."No." + '/' + Rec.Note + '_' + Format(CloseAction));
        exit(true);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92307 "NLA M BK"
{
    PageType = List;
    SourceTable = "NLA Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AoSSC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSFC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSTC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(true);
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSAC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSKC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec."No." := '';
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSCC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTSC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTFC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTTC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Update(true);
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTAC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTKC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec."No." := '';
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCK)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    Rec."No." := '';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTCC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoSC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AoTC)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Rec.Note := 'new';
        Rec.Kind := 4;
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + Format(xRec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    trigger OnClosePage()
    begin
        Log.Add('X_' + Rec."No." + '/' + Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92308 "NLA M X"
{
    PageType = List;
    SourceTable = "NLA Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AXSet)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AXSetUF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AXSetSave)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92309 "NLA M XN"
{
    PageType = List;
    SourceTable = "NLA Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AXSet)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AXSetUF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AXSetSave)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Rec.Note := 'new';
        Rec.Kind := 4;
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + Format(xRec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: the rows of a List under test; its triggers or the objects on it are what is measured
table 96300 "NLA Leave"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Batch; Integer) { }
        field(3; Note; Text[30]) { }
        field(4; Rank; Integer) { }
        field(5; Kind; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Cfg: Record "NLA Write";
        Other: Record "NLA Leave";
    begin
        if not Cfg.Get(-1) then
            exit;
        Other.SetRange("No.", 'K001', Cfg."No.");
        if Cfg.What = 'M' then
            Other.ModifyAll(Batch, 9)
        else
            Other.DeleteAll();
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92310 "NLA M v_T"
{
    PageType = List;
    SourceTable = "NLA Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ASaveZ)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AUpdZ)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92311 "NLA M v_S"
{
    PageType = List;
    SourceTable = "NLA Leave";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ASaveZ)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AUpdZ)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92312 "NLA M v_NT"
{
    PageType = List;
    SourceTable = "NLA Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ASaveZ)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AUpdZ)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Rec.Note := 'new';
        Rec.Kind := 4;
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + Format(xRec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92313 "NLA M v_NS"
{
    PageType = List;
    SourceTable = "NLA Leave";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ASaveZ)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AUpdZ)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Rec.Note := 'new';
        Rec.Kind := 4;
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + Format(xRec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: the rows of a List under test; its triggers or the objects on it are what is measured
table 96301 "NLA ModLog"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Batch; Integer) { }
        field(3; Note; Text[30]) { }
        field(4; Rank; Integer) { }
        field(5; Kind; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "NLA Log";
    begin
        Log.Add('M_' + Rec."No." + '/' + Rec.Note + '/' + Format(Rec.Kind) + '_x' + xRec."No." + '/' + xRec.Note + '/' + Format(xRec.Kind));
    end;
}

// local object: the rows of a List under test; its triggers or the objects on it are what is measured
table 96302 "NLA ModChg"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Batch; Integer) { }
        field(3; Note; Text[30]) { }
        field(4; Rank; Integer) { }
        field(5; Kind; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "NLA Log";
    begin
        Log.Add('M_' + Rec."No." + '/' + Rec.Note + '/' + Format(Rec.Kind) + '_x' + xRec."No." + '/' + xRec.Note + '/' + Format(xRec.Kind));
        Rec.Note := CopyStr(Rec.Note + '+m', 1, 30);
        Rec.Kind := 7;
    end;
}

// local object: the rows of a List under test; its triggers or the objects on it are what is measured
table 96303 "NLA ModSub"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Batch; Integer) { }
        field(3; Note; Text[30]) { }
        field(4; Rank; Integer) { }
        field(5; Kind; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: a table event subscriber whose trace is measured
codeunit 92304 "NLA ModSub Sub"
{
    [EventSubscriber(ObjectType::Table, Database::"NLA ModSub", OnAfterModifyEvent, '', false, false)]
    local procedure OnAfterModify(var Rec: Record "NLA ModSub"; var xRec: Record "NLA ModSub"; RunTrigger: Boolean)
    var
        Log: Codeunit "NLA Log";
    begin
        Log.Add('MS' + Format(RunTrigger, 0, 9) + '_' + Rec."No." + '/' + Rec.Note + '/' + Format(Rec.Kind) + '_x' + xRec."No." + '/' + xRec.Note + '/' + Format(xRec.Kind));
    end;
}

// local object: the rows of a List under test; its triggers or the objects on it are what is measured
table 96304 "NLA ModExt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Batch; Integer) { }
        field(3; Note; Text[30]) { }
        field(4; Rank; Integer) { }
        field(5; Kind; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: table extension trigger code whose trace and change are measured
tableextension 92300 "NLA ModExt Ext" extends "NLA ModExt"
{
    trigger OnBeforeModify()
    var
        Log: Codeunit "NLA Log";
    begin
        Log.Add('ME_' + Rec."No." + '/' + Rec.Note + '/' + Format(Rec.Kind) + '_x' + xRec."No." + '/' + xRec.Note + '/' + Format(xRec.Kind));
        Rec.Kind := 8;
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92314 "NLA M s_ModLog"
{
    PageType = List;
    SourceTable = "NLA ModLog";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ADSAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSAU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADUAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSASAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Rec.Note := 'z';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92315 "NLA M s_NModLog"
{
    PageType = List;
    SourceTable = "NLA ModLog";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ADSAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSAU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADUAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSASAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Rec.Note := 'z';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Rec.Note := 'new';
        Rec.Kind := 4;
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + Format(xRec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92316 "NLA M s_ModChg"
{
    PageType = List;
    SourceTable = "NLA ModChg";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ADSAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSAU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADUAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSASAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Rec.Note := 'z';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92317 "NLA M s_NModChg"
{
    PageType = List;
    SourceTable = "NLA ModChg";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ADSAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSAU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADUAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSASAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Rec.Note := 'z';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Rec.Note := 'new';
        Rec.Kind := 4;
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + Format(xRec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92318 "NLA M s_ModSub"
{
    PageType = List;
    SourceTable = "NLA ModSub";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ADSAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSAU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADUAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSASAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Rec.Note := 'z';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92319 "NLA M s_NModSub"
{
    PageType = List;
    SourceTable = "NLA ModSub";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ADSAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSAU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADUAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSASAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Rec.Note := 'z';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Rec.Note := 'new';
        Rec.Kind := 4;
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + Format(xRec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92320 "NLA M s_ModExt"
{
    PageType = List;
    SourceTable = "NLA ModExt";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ADSAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSAU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADUAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSASAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Rec.Note := 'z';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92321 "NLA M s_NModExt"
{
    PageType = List;
    SourceTable = "NLA ModExt";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ADSAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSAU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADUAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSASAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Rec.Note := 'z';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Rec.Note := 'new';
        Rec.Kind := 4;
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + Format(xRec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92322 "NLA M s_PageMod"
{
    PageType = List;
    SourceTable = "NLA ModLog";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ADSAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSAU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADUAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSASAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Rec.Note := 'z';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('MR_' + Rec."No." + '/' + Rec.Note + '/' + Format(Rec.Kind) + '_x' + xRec."No." + '/' + xRec.Note + '/' + Format(xRec.Kind));
        exit(true);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92323 "NLA M s_NPageMod"
{
    PageType = List;
    SourceTable = "NLA ModLog";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ADSAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSAU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADUAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSASAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Rec.Note := 'z';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Rec.Note := 'new';
        Rec.Kind := 4;
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + Format(xRec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('MR_' + Rec."No." + '/' + Rec.Note + '/' + Format(Rec.Kind) + '_x' + xRec."No." + '/' + xRec.Note + '/' + Format(xRec.Kind));
        exit(true);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92324 "NLA M s_PageModPlain"
{
    PageType = List;
    SourceTable = "NLA Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ADSAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSAU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADUAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSASAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Rec.Note := 'z';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('MR_' + Rec."No." + '/' + Rec.Note + '/' + Format(Rec.Kind) + '_x' + xRec."No." + '/' + xRec.Note + '/' + Format(xRec.Kind));
        exit(true);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its triggers and actions are what is measured
page 92325 "NLA M s_NPageModPlain"
{
    PageType = List;
    SourceTable = "NLA Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ADSAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSAU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADUAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSA)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ADSASAS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Rec.Note := 'z';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Rec.Note := 'new';
        Rec.Kind := 4;
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + Format(xRec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('MR_' + Rec."No." + '/' + Rec.Note + '/' + Format(Rec.Kind) + '_x' + xRec."No." + '/' + xRec.Note + '/' + Format(xRec.Kind));
        exit(true);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}
