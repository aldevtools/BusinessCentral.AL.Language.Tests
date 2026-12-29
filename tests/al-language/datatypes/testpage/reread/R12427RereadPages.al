// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: none
// Probe: al-runner issues 12427 and 12428. Pages of the TestPage reread tests (R12427Reread.al). No tests here.
// BC versions: 27, 28, 29

page 87770 "RR Card"
{
    PageType = Card;
    SourceTable = "RR Row";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Txt; Rec.Txt) { ApplicationArea = All; }
            field(Other; Rec.Other) { ApplicationArea = All; }
            field(Done; Rec.Done) { ApplicationArea = All; }
            field(Members; Rec.Members) { ApplicationArea = All; }
            field(VarC; PageVar) { ApplicationArea = All; }
            field(FnRecC; Rec.UpTxt()) { ApplicationArea = All; }
            field(FnDbC; Rec.MemCount()) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SetNew)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Change: Codeunit "RR Change";
                begin
                    Rec.Txt := 'act';
                    Rec.Done := true;
                    Rec.Modify();
                    Change.AddMember(Rec."No.");
                end;
            }
            action(Nop)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                end;
            }
            action(UpdTrue)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
            action(UpdFalse)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(MemberOnly)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Change: Codeunit "RR Change";
                begin
                    Change.AddMember(Rec."No.");
                end;
            }
        }
    }

    var
        PageVar: Text;
        Me: Integer;
        Log: Codeunit "RR Log";

    trigger OnOpenPage()
    begin
        Me := Log.NextInst();
        Log.Add(Format(Me) + 'O');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Add(Format(Me) + 'F(' + Which + ')');
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add(Format(Me) + 'G');
        PageVar := Rec.Txt;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Format(Me) + 'C');
    end;
}

page 87771 "RR Card Bare"
{
    PageType = Card;
    SourceTable = "RR Row";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Txt; Rec.Txt) { ApplicationArea = All; }
            field(Other; Rec.Other) { ApplicationArea = All; }
            field(Done; Rec.Done) { ApplicationArea = All; }
            field(Members; Rec.Members) { ApplicationArea = All; }
            field(FnRecC; Rec.UpTxt()) { ApplicationArea = All; }
            field(FnDbC; Rec.MemCount()) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SetNew)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.Done := true;
                    Rec.Modify();
                end;
            }
            action(Nop)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                end;
            }
        }
    }
}

page 87772 "RR List"
{
    PageType = List;
    SourceTable = "RR Row";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(Done; Rec.Done) { ApplicationArea = All; }
                field(Members; Rec.Members) { ApplicationArea = All; }
                field(VarC; PageVar) { ApplicationArea = All; }
                field(FnRecC; Rec.UpTxt()) { ApplicationArea = All; }
                field(FnDbC; Rec.MemCount()) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SetNew)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Change: Codeunit "RR Change";
                begin
                    Rec.Txt := 'act';
                    Rec.Done := true;
                    Rec.Modify();
                    Change.AddMember(Rec."No.");
                end;
            }
            action(Nop)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                end;
            }
        }
    }

    var
        PageVar: Text;
        Me: Integer;
        Log: Codeunit "RR Log";

    trigger OnOpenPage()
    begin
        Me := Log.NextInst();
        Log.Add(Format(Me) + 'O');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Add(Format(Me) + 'F(' + Which + ')');
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add(Format(Me) + 'G' + Rec."No.");
        PageVar := Rec.Txt;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Format(Me) + 'C' + Rec."No.");
    end;
}

page 87773 "RR Card Two"
{
    PageType = Card;
    SourceTable = "RR Row";

    layout
    {
        area(Content)
        {
            field(Txt; Rec.Txt) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SetNew)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Change: Codeunit "RR Change";
                begin
                    Change.Change(Rec."No.", 'act');
                end;
            }
        }
    }
}

page 93924 "RR Card Temp"
{
    PageType = Card;
    SourceTable = "RR Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Txt; Rec.Txt) { ApplicationArea = All; }
            field(Other; Rec.Other) { ApplicationArea = All; }
            field(Done; Rec.Done) { ApplicationArea = All; }
            field(Members; Rec.Members) { ApplicationArea = All; }
            field(VarC; PageVar) { ApplicationArea = All; }
            field(FnRecC; Rec.UpTxt()) { ApplicationArea = All; }
            field(FnDbC; Rec.MemCount()) { ApplicationArea = All; }
        }
    }

    var
        PageVar: Text;
        Me: Integer;
        Log: Codeunit "RR Log";

    trigger OnOpenPage()
    var
        Row: Record "RR Row";
    begin
        Me := Log.NextInst();
        Log.Add(Format(Me) + 'O');
        Row.Get('X');
        Rec := Row;
        Rec.Insert();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add(Format(Me) + 'G');
        PageVar := Rec.Txt;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Format(Me) + 'C');
    end;
}

page 93925 "RR Doc"
{
    PageType = Document;
    SourceTable = "RR Row";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Txt; Rec.Txt) { ApplicationArea = All; }
            field(Members; Rec.Members) { ApplicationArea = All; }
            part(Lines; "RR Part")
            {
                ApplicationArea = All;
                SubPageLink = Owner = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                end;
            }
        }
    }

    var
        Me: Integer;
        Log: Codeunit "RR Log";

    trigger OnOpenPage()
    begin
        Me := Log.NextInst();
        Log.Add(Format(Me) + 'O');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add(Format(Me) + 'G');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Format(Me) + 'C');
    end;
}

page 93926 "RR Part"
{
    PageType = ListPart;
    SourceTable = "RR Line";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(LineTxt; Rec.Txt) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "RR Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('pG' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('pC' + Format(Rec."Line No."));
    end;
}

page 93927 "RR Line List"
{
    PageType = List;
    SourceTable = "RR Line";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(LineTxt; Rec.Txt) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SetLine)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.Txt := 'act';
                    Rec.Modify();
                end;
            }
            action(Nop)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                end;
            }
        }
    }
}
