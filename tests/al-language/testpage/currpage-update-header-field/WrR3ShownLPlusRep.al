// What the controls of a modal Card and ListPlus show for each row, where the page reads other rows after the row it opens on
// (al-runner issue 6924): B1..B3 in the view, the page handed the row in the test name. HV and RV show a page variable that
// OnAfterGetRecord sets (outside and inside the repeater), HE and RE an expression over it, HF a function of the page. A cell
// is `<step>=<Tag>/<header value>/<row value>:<rows OnAfterGetRecord ran for>`. local object: the page shape is what the cells measure.

page 64686 "LT WR3 S LPlusRep"
{
    PageType = ListPlus;
    SourceTable = "LT WR2 Line";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(OrderNoFld; OrderNo) { ApplicationArea = All; trigger OnValidate() begin Body(); end; }
                field(HV; HeaderTxt) { ApplicationArea = All; Editable = false; }
                field(HE; 'e' + HeaderTxt) { ApplicationArea = All; Editable = false; }
                field(HF; GetHeader()) { ApplicationArea = All; Editable = false; }
                field(HEn; OrderNo) { ApplicationArea = All; Enabled = Odd; }
                field(HVi; OrderNo) { ApplicationArea = All; Visible = Odd; }
                field(HEd; OrderNo) { ApplicationArea = All; Editable = Odd; }
                field(HCap; OrderNo) { ApplicationArea = All; CaptionClass = '3,' + HeaderTxt; }
            }
            repeater(Lines)
            {
                field(Tag; Rec.Tag) { ApplicationArea = All; Editable = false; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; Editable = false; }
                field(RV; RowTxt) { ApplicationArea = All; Editable = false; }
                field(RE; 'e' + RowTxt) { ApplicationArea = All; Editable = false; }
                field(REn; Rec."Document No.") { ApplicationArea = All; Enabled = Odd; }
                field(REd; Rec."Document No.") { ApplicationArea = All; Editable = Odd; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(SeeAction) { ApplicationArea = All; trigger OnAction() begin Log.Add('S'); end; }
            action(OddAction) { ApplicationArea = All; Enabled = Odd; trigger OnAction() begin Log.Add('O'); end; }
        }
    }

    trigger OnOpenPage()
    begin
        case Cfg.GetPagePos() of
            'first':
                if Rec.FindFirst() then;
            'last':
                if Rec.FindLast() then;
        end;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add(Rec.Tag);
        HeaderTxt := Rec.Tag;
        RowTxt := Rec.Tag;
        Odd := Rec."Line No." <> 20000;
    end;

    var
        Log: Codeunit "LT WR2 Log";
        Cfg: Codeunit "LT WR3 Open Cfg";
        OrderNo: Code[20];
        HeaderTxt: Text;
        RowTxt: Text;
        Odd: Boolean;

    local procedure GetHeader(): Text
    begin
        exit('f' + HeaderTxt);
    end;

    local procedure Body()
    begin
        Log.Add('[' + Rec.Tag);
        case Cfg.GetMode() of
            'delcur':
                Rec.Delete();
            'clear':
                Rec.Reset();
            'noupdset':
                HeaderTxt := 'T';
        end;
        if not Cfg.GetMode().StartsWith('noupd') then
            CurrPage.Update(false);
        Log.Add(']' + Rec.Tag);
    end;
}

codeunit 64686 "LT WR3 S LPlusRep Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT WR2 Log";
        Cfg: Codeunit "LT WR3 Open Cfg";
        Out: Text;
        Mode: Text;
        Walk: Text;
        Prop: Text;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_variable()
    begin
        Cell('hand', 'B1', '', '', 'read', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'nochg', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|val=B1/B1/B1:[B1 ]B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'noupd', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|val=B1/B1/B1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'noupdset', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|val=B1/T/B1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'act', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|act=B1/B1/B1:B1 S B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'clear', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|val=B1/B1/B1:[B1 ]B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B1', '', '', 'delcur', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|val=B2/B2/B2:[B1 ]B1 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_expression()
    begin
        Cell('hand', 'B1', '', '', 'read', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'nochg', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|val=B1/eB1/eB1:[B1 ]B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'noupd', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|val=B1/eB1/eB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'noupdset', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|val=B1/eT/eB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'act', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|act=B1/eB1/eB1:B1 S B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'clear', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|val=B1/eB1/eB1:[B1 ]B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B1', '', '', 'delcur', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|val=B2/eB2/eB2:[B1 ]B1 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_function()
    begin
        Cell('hand', 'B1', '', '', 'read', 'F', 'open=B1/fB1:B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'nochg', 'F', 'open=B1/fB1:B1 B2 B3 B1|val=B1/fB1:[B1 ]B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'noupd', 'F', 'open=B1/fB1:B1 B2 B3 B1|val=B1/fB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'noupdset', 'F', 'open=B1/fB1:B1 B2 B3 B1|val=B1/fT:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'act', 'F', 'open=B1/fB1:B1 B2 B3 B1|act=B1/fB1:B1 S B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'clear', 'F', 'open=B1/fB1:B1 B2 B3 B1|val=B1/fB1:[B1 ]B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B1', '', '', 'delcur', 'F', 'open=B1/fB1:B1 B2 B3 B1|val=B2/fB2:[B1 ]B1 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_prev_variable()
    begin
        Cell('hand', 'B1', '', 'prev', 'read', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|prev no=B1/B1/B1:|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'nochg', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|prev no=B1/B1/B1:|val=B1/B1/B1:[B1 ]B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'noupd', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|prev no=B1/B1/B1:|val=B1/B1/B1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'noupdset', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|prev no=B1/B1/B1:|val=B1/T/B1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'act', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|prev no=B1/B1/B1:|act=B1/B1/B1:B1 S B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'clear', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|prev no=B1/B1/B1:|val=B1/B1/B1:[B1 ]B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B1', '', 'prev', 'delcur', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|prev no=B1/B1/B1:|val=B2/B2/B2:[B1 ]B1 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_prev_expression()
    begin
        Cell('hand', 'B1', '', 'prev', 'read', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|prev no=B1/eB1/eB1:|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'nochg', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|prev no=B1/eB1/eB1:|val=B1/eB1/eB1:[B1 ]B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'noupd', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|prev no=B1/eB1/eB1:|val=B1/eB1/eB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'noupdset', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|prev no=B1/eB1/eB1:|val=B1/eT/eB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'act', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|prev no=B1/eB1/eB1:|act=B1/eB1/eB1:B1 S B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'clear', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|prev no=B1/eB1/eB1:|val=B1/eB1/eB1:[B1 ]B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B1', '', 'prev', 'delcur', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|prev no=B1/eB1/eB1:|val=B2/eB2/eB2:[B1 ]B1 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_prev_function()
    begin
        Cell('hand', 'B1', '', 'prev', 'read', 'F', 'open=B1/fB1:B1 B2 B3 B1|prev no=B1/fB1:|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'nochg', 'F', 'open=B1/fB1:B1 B2 B3 B1|prev no=B1/fB1:|val=B1/fB1:[B1 ]B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'noupd', 'F', 'open=B1/fB1:B1 B2 B3 B1|prev no=B1/fB1:|val=B1/fB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'noupdset', 'F', 'open=B1/fB1:B1 B2 B3 B1|prev no=B1/fB1:|val=B1/fT:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'act', 'F', 'open=B1/fB1:B1 B2 B3 B1|prev no=B1/fB1:|act=B1/fB1:B1 S B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'clear', 'F', 'open=B1/fB1:B1 B2 B3 B1|prev no=B1/fB1:|val=B1/fB1:[B1 ]B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B1', '', 'prev', 'delcur', 'F', 'open=B1/fB1:B1 B2 B3 B1|prev no=B1/fB1:|val=B2/fB2:[B1 ]B1 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_next_variable()
    begin
        Cell('hand', 'B1', '', 'next', 'read', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|next=B2/B2/B2:|ok=B2|res=');
        Cell('hand', 'B1', '', 'next', 'nochg', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|next=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B1', '', 'next', 'noupd', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|next=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B1', '', 'next', 'noupdset', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|next=B2/B2/B2:|val=B2/T/B2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B1', '', 'next', 'act', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|next=B2/B2/B2:|act=B2/B2/B2:B2 B2 S B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B1', '', 'next', 'clear', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|next=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2 B1 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B1', '', 'next', 'delcur', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|next=B2/B2/B2:|val=B1/B1/B1:B2 [B2 ]B2 B1 B1 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_next_expression()
    begin
        Cell('hand', 'B1', '', 'next', 'read', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|next=B2/eB2/eB2:|ok=B2|res=');
        Cell('hand', 'B1', '', 'next', 'nochg', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|next=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B1', '', 'next', 'noupd', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|next=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B1', '', 'next', 'noupdset', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|next=B2/eB2/eB2:|val=B2/eT/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B1', '', 'next', 'act', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|next=B2/eB2/eB2:|act=B2/eB2/eB2:B2 B2 S B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B1', '', 'next', 'clear', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|next=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2 B1 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B1', '', 'next', 'delcur', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|next=B2/eB2/eB2:|val=B1/eB1/eB1:B2 [B2 ]B2 B1 B1 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_next_function()
    begin
        Cell('hand', 'B1', '', 'next', 'read', 'F', 'open=B1/fB1:B1 B2 B3 B1|next=B2/fB2:|ok=B2|res=');
        Cell('hand', 'B1', '', 'next', 'nochg', 'F', 'open=B1/fB1:B1 B2 B3 B1|next=B2/fB2:|val=B2/fB2:B2 [B2 ]B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B1', '', 'next', 'noupd', 'F', 'open=B1/fB1:B1 B2 B3 B1|next=B2/fB2:|val=B2/fB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B1', '', 'next', 'noupdset', 'F', 'open=B1/fB1:B1 B2 B3 B1|next=B2/fB2:|val=B2/fT:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B1', '', 'next', 'act', 'F', 'open=B1/fB1:B1 B2 B3 B1|next=B2/fB2:|act=B2/fB2:B2 B2 S B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B1', '', 'next', 'clear', 'F', 'open=B1/fB1:B1 B2 B3 B1|next=B2/fB2:|val=B2/fB2:B2 [B2 ]B2 B1 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B1', '', 'next', 'delcur', 'F', 'open=B1/fB1:B1 B2 B3 B1|next=B2/fB2:|val=B1/fB1:B2 [B2 ]B2 B1 B1 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_first_variable()
    begin
        Cell('hand', 'B1', 'first', '', 'read', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'first', '', 'nochg', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|val=B1/B1/B1:[B1 ]B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'first', '', 'noupd', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|val=B1/B1/B1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'first', '', 'noupdset', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|val=B1/T/B1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'first', '', 'act', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|act=B1/B1/B1:B1 S B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'first', '', 'clear', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|val=B1/B1/B1:[B1 ]B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B1', 'first', '', 'delcur', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|val=B2/B2/B2:[B1 ]B1 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_first_expression()
    begin
        Cell('hand', 'B1', 'first', '', 'read', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'first', '', 'nochg', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|val=B1/eB1/eB1:[B1 ]B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'first', '', 'noupd', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|val=B1/eB1/eB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'first', '', 'noupdset', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|val=B1/eT/eB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'first', '', 'act', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|act=B1/eB1/eB1:B1 S B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'first', '', 'clear', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|val=B1/eB1/eB1:[B1 ]B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B1', 'first', '', 'delcur', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|val=B2/eB2/eB2:[B1 ]B1 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_first_function()
    begin
        Cell('hand', 'B1', 'first', '', 'read', 'F', 'open=B1/fB1:B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'first', '', 'nochg', 'F', 'open=B1/fB1:B1 B2 B3 B1|val=B1/fB1:[B1 ]B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'first', '', 'noupd', 'F', 'open=B1/fB1:B1 B2 B3 B1|val=B1/fB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'first', '', 'noupdset', 'F', 'open=B1/fB1:B1 B2 B3 B1|val=B1/fT:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'first', '', 'act', 'F', 'open=B1/fB1:B1 B2 B3 B1|act=B1/fB1:B1 S B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'first', '', 'clear', 'F', 'open=B1/fB1:B1 B2 B3 B1|val=B1/fB1:[B1 ]B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B1', 'first', '', 'delcur', 'F', 'open=B1/fB1:B1 B2 B3 B1|val=B2/fB2:[B1 ]B1 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_first_prev_variable()
    begin
        Cell('hand', 'B1', 'first', 'prev', 'read', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|prev no=B1/B1/B1:|ok=|res=');
        Cell('hand', 'B1', 'first', 'prev', 'nochg', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|prev no=B1/B1/B1:|val=B1/B1/B1:[B1 ]B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'first', 'prev', 'noupd', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|prev no=B1/B1/B1:|val=B1/B1/B1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'first', 'prev', 'noupdset', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|prev no=B1/B1/B1:|val=B1/T/B1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'first', 'prev', 'act', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|prev no=B1/B1/B1:|act=B1/B1/B1:B1 S B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'first', 'prev', 'clear', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|prev no=B1/B1/B1:|val=B1/B1/B1:[B1 ]B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B1', 'first', 'prev', 'delcur', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|prev no=B1/B1/B1:|val=B2/B2/B2:[B1 ]B1 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_first_prev_expression()
    begin
        Cell('hand', 'B1', 'first', 'prev', 'read', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|prev no=B1/eB1/eB1:|ok=|res=');
        Cell('hand', 'B1', 'first', 'prev', 'nochg', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|prev no=B1/eB1/eB1:|val=B1/eB1/eB1:[B1 ]B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'first', 'prev', 'noupd', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|prev no=B1/eB1/eB1:|val=B1/eB1/eB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'first', 'prev', 'noupdset', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|prev no=B1/eB1/eB1:|val=B1/eT/eB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'first', 'prev', 'act', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|prev no=B1/eB1/eB1:|act=B1/eB1/eB1:B1 S B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'first', 'prev', 'clear', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|prev no=B1/eB1/eB1:|val=B1/eB1/eB1:[B1 ]B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B1', 'first', 'prev', 'delcur', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|prev no=B1/eB1/eB1:|val=B2/eB2/eB2:[B1 ]B1 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_first_prev_function()
    begin
        Cell('hand', 'B1', 'first', 'prev', 'read', 'F', 'open=B1/fB1:B1 B2 B3 B1|prev no=B1/fB1:|ok=|res=');
        Cell('hand', 'B1', 'first', 'prev', 'nochg', 'F', 'open=B1/fB1:B1 B2 B3 B1|prev no=B1/fB1:|val=B1/fB1:[B1 ]B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'first', 'prev', 'noupd', 'F', 'open=B1/fB1:B1 B2 B3 B1|prev no=B1/fB1:|val=B1/fB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'first', 'prev', 'noupdset', 'F', 'open=B1/fB1:B1 B2 B3 B1|prev no=B1/fB1:|val=B1/fT:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'first', 'prev', 'act', 'F', 'open=B1/fB1:B1 B2 B3 B1|prev no=B1/fB1:|act=B1/fB1:B1 S B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'first', 'prev', 'clear', 'F', 'open=B1/fB1:B1 B2 B3 B1|prev no=B1/fB1:|val=B1/fB1:[B1 ]B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B1', 'first', 'prev', 'delcur', 'F', 'open=B1/fB1:B1 B2 B3 B1|prev no=B1/fB1:|val=B2/fB2:[B1 ]B1 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_first_next_variable()
    begin
        Cell('hand', 'B1', 'first', 'next', 'read', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|next=B2/B2/B2:|ok=B2|res=');
        Cell('hand', 'B1', 'first', 'next', 'nochg', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|next=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B1', 'first', 'next', 'noupd', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|next=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B1', 'first', 'next', 'noupdset', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|next=B2/B2/B2:|val=B2/T/B2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B1', 'first', 'next', 'act', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|next=B2/B2/B2:|act=B2/B2/B2:B2 B2 S B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B1', 'first', 'next', 'clear', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|next=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2 B1 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B1', 'first', 'next', 'delcur', 'V', 'open=B1/B1/B1:B1 B2 B3 B1|next=B2/B2/B2:|val=B1/B1/B1:B2 [B2 ]B2 B1 B1 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_first_next_expression()
    begin
        Cell('hand', 'B1', 'first', 'next', 'read', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|next=B2/eB2/eB2:|ok=B2|res=');
        Cell('hand', 'B1', 'first', 'next', 'nochg', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|next=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B1', 'first', 'next', 'noupd', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|next=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B1', 'first', 'next', 'noupdset', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|next=B2/eB2/eB2:|val=B2/eT/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B1', 'first', 'next', 'act', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|next=B2/eB2/eB2:|act=B2/eB2/eB2:B2 B2 S B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B1', 'first', 'next', 'clear', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|next=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2 B1 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B1', 'first', 'next', 'delcur', 'E', 'open=B1/eB1/eB1:B1 B2 B3 B1|next=B2/eB2/eB2:|val=B1/eB1/eB1:B2 [B2 ]B2 B1 B1 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_first_next_function()
    begin
        Cell('hand', 'B1', 'first', 'next', 'read', 'F', 'open=B1/fB1:B1 B2 B3 B1|next=B2/fB2:|ok=B2|res=');
        Cell('hand', 'B1', 'first', 'next', 'nochg', 'F', 'open=B1/fB1:B1 B2 B3 B1|next=B2/fB2:|val=B2/fB2:B2 [B2 ]B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B1', 'first', 'next', 'noupd', 'F', 'open=B1/fB1:B1 B2 B3 B1|next=B2/fB2:|val=B2/fB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B1', 'first', 'next', 'noupdset', 'F', 'open=B1/fB1:B1 B2 B3 B1|next=B2/fB2:|val=B2/fT:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B1', 'first', 'next', 'act', 'F', 'open=B1/fB1:B1 B2 B3 B1|next=B2/fB2:|act=B2/fB2:B2 B2 S B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B1', 'first', 'next', 'clear', 'F', 'open=B1/fB1:B1 B2 B3 B1|next=B2/fB2:|val=B2/fB2:B2 [B2 ]B2 B1 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B1', 'first', 'next', 'delcur', 'F', 'open=B1/fB1:B1 B2 B3 B1|next=B2/fB2:|val=B1/fB1:B2 [B2 ]B2 B1 B1 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_last_variable()
    begin
        Cell('hand', 'B1', 'last', '', 'read', 'V', 'open=B1/B1/B1:B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'last', '', 'nochg', 'V', 'open=B1/B1/B1:B1 B1 B2 B3 B1|val=B1/B1/B1:[B1 ]B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'last', '', 'noupd', 'V', 'open=B1/B1/B1:B1 B1 B2 B3 B1|val=B1/B1/B1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'last', '', 'noupdset', 'V', 'open=B1/B1/B1:B1 B1 B2 B3 B1|val=B1/T/B1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'last', '', 'act', 'V', 'open=B1/B1/B1:B1 B1 B2 B3 B1|act=B1/B1/B1:B1 S B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'last', '', 'clear', 'V', 'open=B1/B1/B1:B1 B1 B2 B3 B1|val=B1/B1/B1:[B1 ]B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B1', 'last', '', 'delcur', 'V', 'open=B1/B1/B1:B1 B1 B2 B3 B1|val=B2/B2/B2:[B1 ]B1 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_last_expression()
    begin
        Cell('hand', 'B1', 'last', '', 'read', 'E', 'open=B1/eB1/eB1:B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'last', '', 'nochg', 'E', 'open=B1/eB1/eB1:B1 B1 B2 B3 B1|val=B1/eB1/eB1:[B1 ]B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'last', '', 'noupd', 'E', 'open=B1/eB1/eB1:B1 B1 B2 B3 B1|val=B1/eB1/eB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'last', '', 'noupdset', 'E', 'open=B1/eB1/eB1:B1 B1 B2 B3 B1|val=B1/eT/eB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'last', '', 'act', 'E', 'open=B1/eB1/eB1:B1 B1 B2 B3 B1|act=B1/eB1/eB1:B1 S B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'last', '', 'clear', 'E', 'open=B1/eB1/eB1:B1 B1 B2 B3 B1|val=B1/eB1/eB1:[B1 ]B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B1', 'last', '', 'delcur', 'E', 'open=B1/eB1/eB1:B1 B1 B2 B3 B1|val=B2/eB2/eB2:[B1 ]B1 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_last_function()
    begin
        Cell('hand', 'B1', 'last', '', 'read', 'F', 'open=B1/fB1:B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'last', '', 'nochg', 'F', 'open=B1/fB1:B1 B1 B2 B3 B1|val=B1/fB1:[B1 ]B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'last', '', 'noupd', 'F', 'open=B1/fB1:B1 B1 B2 B3 B1|val=B1/fB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'last', '', 'noupdset', 'F', 'open=B1/fB1:B1 B1 B2 B3 B1|val=B1/fT:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'last', '', 'act', 'F', 'open=B1/fB1:B1 B1 B2 B3 B1|act=B1/fB1:B1 S B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'last', '', 'clear', 'F', 'open=B1/fB1:B1 B1 B2 B3 B1|val=B1/fB1:[B1 ]B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B1', 'last', '', 'delcur', 'F', 'open=B1/fB1:B1 B1 B2 B3 B1|val=B2/fB2:[B1 ]B1 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_last_prev_variable()
    begin
        Cell('hand', 'B1', 'last', 'prev', 'read', 'V', 'open=B1/B1/B1:B1 B1 B2 B3 B1|prev no=B1/B1/B1:|ok=|res=');
        Cell('hand', 'B1', 'last', 'prev', 'nochg', 'V', 'open=B1/B1/B1:B1 B1 B2 B3 B1|prev no=B1/B1/B1:|val=B1/B1/B1:[B1 ]B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'last', 'prev', 'noupd', 'V', 'open=B1/B1/B1:B1 B1 B2 B3 B1|prev no=B1/B1/B1:|val=B1/B1/B1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'last', 'prev', 'noupdset', 'V', 'open=B1/B1/B1:B1 B1 B2 B3 B1|prev no=B1/B1/B1:|val=B1/T/B1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'last', 'prev', 'act', 'V', 'open=B1/B1/B1:B1 B1 B2 B3 B1|prev no=B1/B1/B1:|act=B1/B1/B1:B1 S B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'last', 'prev', 'clear', 'V', 'open=B1/B1/B1:B1 B1 B2 B3 B1|prev no=B1/B1/B1:|val=B1/B1/B1:[B1 ]B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B1', 'last', 'prev', 'delcur', 'V', 'open=B1/B1/B1:B1 B1 B2 B3 B1|prev no=B1/B1/B1:|val=B2/B2/B2:[B1 ]B1 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_last_prev_expression()
    begin
        Cell('hand', 'B1', 'last', 'prev', 'read', 'E', 'open=B1/eB1/eB1:B1 B1 B2 B3 B1|prev no=B1/eB1/eB1:|ok=|res=');
        Cell('hand', 'B1', 'last', 'prev', 'nochg', 'E', 'open=B1/eB1/eB1:B1 B1 B2 B3 B1|prev no=B1/eB1/eB1:|val=B1/eB1/eB1:[B1 ]B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'last', 'prev', 'noupd', 'E', 'open=B1/eB1/eB1:B1 B1 B2 B3 B1|prev no=B1/eB1/eB1:|val=B1/eB1/eB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'last', 'prev', 'noupdset', 'E', 'open=B1/eB1/eB1:B1 B1 B2 B3 B1|prev no=B1/eB1/eB1:|val=B1/eT/eB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'last', 'prev', 'act', 'E', 'open=B1/eB1/eB1:B1 B1 B2 B3 B1|prev no=B1/eB1/eB1:|act=B1/eB1/eB1:B1 S B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'last', 'prev', 'clear', 'E', 'open=B1/eB1/eB1:B1 B1 B2 B3 B1|prev no=B1/eB1/eB1:|val=B1/eB1/eB1:[B1 ]B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B1', 'last', 'prev', 'delcur', 'E', 'open=B1/eB1/eB1:B1 B1 B2 B3 B1|prev no=B1/eB1/eB1:|val=B2/eB2/eB2:[B1 ]B1 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_last_prev_function()
    begin
        Cell('hand', 'B1', 'last', 'prev', 'read', 'F', 'open=B1/fB1:B1 B1 B2 B3 B1|prev no=B1/fB1:|ok=|res=');
        Cell('hand', 'B1', 'last', 'prev', 'nochg', 'F', 'open=B1/fB1:B1 B1 B2 B3 B1|prev no=B1/fB1:|val=B1/fB1:[B1 ]B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'last', 'prev', 'noupd', 'F', 'open=B1/fB1:B1 B1 B2 B3 B1|prev no=B1/fB1:|val=B1/fB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'last', 'prev', 'noupdset', 'F', 'open=B1/fB1:B1 B1 B2 B3 B1|prev no=B1/fB1:|val=B1/fT:[B1 ]B1|ok=|res=');
        Cell('hand', 'B1', 'last', 'prev', 'act', 'F', 'open=B1/fB1:B1 B1 B2 B3 B1|prev no=B1/fB1:|act=B1/fB1:B1 S B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', 'last', 'prev', 'clear', 'F', 'open=B1/fB1:B1 B1 B2 B3 B1|prev no=B1/fB1:|val=B1/fB1:[B1 ]B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B1', 'last', 'prev', 'delcur', 'F', 'open=B1/fB1:B1 B1 B2 B3 B1|prev no=B1/fB1:|val=B2/fB2:[B1 ]B1 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_last_next_variable()
    begin
        Cell('hand', 'B1', 'last', 'next', 'read', 'V', 'open=B1/B1/B1:B1 B1 B2 B3 B1|next=B2/B2/B2:|ok=B2|res=');
        Cell('hand', 'B1', 'last', 'next', 'nochg', 'V', 'open=B1/B1/B1:B1 B1 B2 B3 B1|next=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B1', 'last', 'next', 'noupd', 'V', 'open=B1/B1/B1:B1 B1 B2 B3 B1|next=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B1', 'last', 'next', 'noupdset', 'V', 'open=B1/B1/B1:B1 B1 B2 B3 B1|next=B2/B2/B2:|val=B2/T/B2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B1', 'last', 'next', 'act', 'V', 'open=B1/B1/B1:B1 B1 B2 B3 B1|next=B2/B2/B2:|act=B2/B2/B2:B2 B2 S B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B1', 'last', 'next', 'clear', 'V', 'open=B1/B1/B1:B1 B1 B2 B3 B1|next=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2 B1 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B1', 'last', 'next', 'delcur', 'V', 'open=B1/B1/B1:B1 B1 B2 B3 B1|next=B2/B2/B2:|val=B1/B1/B1:B2 [B2 ]B2 B1 B1 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_last_next_expression()
    begin
        Cell('hand', 'B1', 'last', 'next', 'read', 'E', 'open=B1/eB1/eB1:B1 B1 B2 B3 B1|next=B2/eB2/eB2:|ok=B2|res=');
        Cell('hand', 'B1', 'last', 'next', 'nochg', 'E', 'open=B1/eB1/eB1:B1 B1 B2 B3 B1|next=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B1', 'last', 'next', 'noupd', 'E', 'open=B1/eB1/eB1:B1 B1 B2 B3 B1|next=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B1', 'last', 'next', 'noupdset', 'E', 'open=B1/eB1/eB1:B1 B1 B2 B3 B1|next=B2/eB2/eB2:|val=B2/eT/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B1', 'last', 'next', 'act', 'E', 'open=B1/eB1/eB1:B1 B1 B2 B3 B1|next=B2/eB2/eB2:|act=B2/eB2/eB2:B2 B2 S B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B1', 'last', 'next', 'clear', 'E', 'open=B1/eB1/eB1:B1 B1 B2 B3 B1|next=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2 B1 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B1', 'last', 'next', 'delcur', 'E', 'open=B1/eB1/eB1:B1 B1 B2 B3 B1|next=B2/eB2/eB2:|val=B1/eB1/eB1:B2 [B2 ]B2 B1 B1 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_last_next_function()
    begin
        Cell('hand', 'B1', 'last', 'next', 'read', 'F', 'open=B1/fB1:B1 B1 B2 B3 B1|next=B2/fB2:|ok=B2|res=');
        Cell('hand', 'B1', 'last', 'next', 'nochg', 'F', 'open=B1/fB1:B1 B1 B2 B3 B1|next=B2/fB2:|val=B2/fB2:B2 [B2 ]B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B1', 'last', 'next', 'noupd', 'F', 'open=B1/fB1:B1 B1 B2 B3 B1|next=B2/fB2:|val=B2/fB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B1', 'last', 'next', 'noupdset', 'F', 'open=B1/fB1:B1 B1 B2 B3 B1|next=B2/fB2:|val=B2/fT:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B1', 'last', 'next', 'act', 'F', 'open=B1/fB1:B1 B1 B2 B3 B1|next=B2/fB2:|act=B2/fB2:B2 B2 S B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B1', 'last', 'next', 'clear', 'F', 'open=B1/fB1:B1 B1 B2 B3 B1|next=B2/fB2:|val=B2/fB2:B2 [B2 ]B2 B1 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B1', 'last', 'next', 'delcur', 'F', 'open=B1/fB1:B1 B1 B2 B3 B1|next=B2/fB2:|val=B1/fB1:B2 [B2 ]B2 B1 B1 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_variable()
    begin
        Cell('hand', 'B2', '', '', 'read', 'V', 'open=B2/B2/B2:B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', '', '', 'nochg', 'V', 'open=B2/B2/B2:B2 B3 B2 B1|val=B2/B2/B2:B2 [B2 ]B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', '', '', 'noupd', 'V', 'open=B2/B2/B2:B2 B3 B2 B1|val=B2/B2/B2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B2', '', '', 'noupdset', 'V', 'open=B2/B2/B2:B2 B3 B2 B1|val=B2/T/B2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B2', '', '', 'act', 'V', 'open=B2/B2/B2:B2 B3 B2 B1|act=B2/B2/B2:B2 B2 S B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', '', '', 'clear', 'V', 'open=B2/B2/B2:B2 B3 B2 B1|val=B2/B2/B2:B2 [B2 ]B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B2', '', '', 'delcur', 'V', 'open=B2/B2/B2:B2 B3 B2 B1|val=B3/B3/B3:B2 [B2 ]B2 B3 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_expression()
    begin
        Cell('hand', 'B2', '', '', 'read', 'E', 'open=B2/eB2/eB2:B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', '', '', 'nochg', 'E', 'open=B2/eB2/eB2:B2 B3 B2 B1|val=B2/eB2/eB2:B2 [B2 ]B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', '', '', 'noupd', 'E', 'open=B2/eB2/eB2:B2 B3 B2 B1|val=B2/eB2/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B2', '', '', 'noupdset', 'E', 'open=B2/eB2/eB2:B2 B3 B2 B1|val=B2/eT/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B2', '', '', 'act', 'E', 'open=B2/eB2/eB2:B2 B3 B2 B1|act=B2/eB2/eB2:B2 B2 S B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', '', '', 'clear', 'E', 'open=B2/eB2/eB2:B2 B3 B2 B1|val=B2/eB2/eB2:B2 [B2 ]B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B2', '', '', 'delcur', 'E', 'open=B2/eB2/eB2:B2 B3 B2 B1|val=B3/eB3/eB3:B2 [B2 ]B2 B3 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_function()
    begin
        Cell('hand', 'B2', '', '', 'read', 'F', 'open=B2/fB2:B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', '', '', 'nochg', 'F', 'open=B2/fB2:B2 B3 B2 B1|val=B2/fB2:B2 [B2 ]B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', '', '', 'noupd', 'F', 'open=B2/fB2:B2 B3 B2 B1|val=B2/fB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B2', '', '', 'noupdset', 'F', 'open=B2/fB2:B2 B3 B2 B1|val=B2/fT:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B2', '', '', 'act', 'F', 'open=B2/fB2:B2 B3 B2 B1|act=B2/fB2:B2 B2 S B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', '', '', 'clear', 'F', 'open=B2/fB2:B2 B3 B2 B1|val=B2/fB2:B2 [B2 ]B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B2', '', '', 'delcur', 'F', 'open=B2/fB2:B2 B3 B2 B1|val=B3/fB3:B2 [B2 ]B2 B3 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_prev_variable()
    begin
        Cell('hand', 'B2', '', 'prev', 'read', 'V', 'open=B2/B2/B2:B2 B3 B2 B1|prev=B1/B1/B1:|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'nochg', 'V', 'open=B2/B2/B2:B2 B3 B2 B1|prev=B1/B1/B1:|val=B1/B1/B1:[B1 ]B1 B2 B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'noupd', 'V', 'open=B2/B2/B2:B2 B3 B2 B1|prev=B1/B1/B1:|val=B1/B1/B1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'noupdset', 'V', 'open=B2/B2/B2:B2 B3 B2 B1|prev=B1/B1/B1:|val=B1/T/B1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'act', 'V', 'open=B2/B2/B2:B2 B3 B2 B1|prev=B1/B1/B1:|act=B1/B1/B1:B1 S B1 B2 B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'clear', 'V', 'open=B2/B2/B2:B2 B3 B2 B1|prev=B1/B1/B1:|val=B1/B1/B1:[B1 ]B1 B2 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B2', '', 'prev', 'delcur', 'V', 'open=B2/B2/B2:B2 B3 B2 B1|prev=B1/B1/B1:|val=B2/B2/B2:[B1 ]B1 B2 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_prev_expression()
    begin
        Cell('hand', 'B2', '', 'prev', 'read', 'E', 'open=B2/eB2/eB2:B2 B3 B2 B1|prev=B1/eB1/eB1:|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'nochg', 'E', 'open=B2/eB2/eB2:B2 B3 B2 B1|prev=B1/eB1/eB1:|val=B1/eB1/eB1:[B1 ]B1 B2 B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'noupd', 'E', 'open=B2/eB2/eB2:B2 B3 B2 B1|prev=B1/eB1/eB1:|val=B1/eB1/eB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'noupdset', 'E', 'open=B2/eB2/eB2:B2 B3 B2 B1|prev=B1/eB1/eB1:|val=B1/eT/eB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'act', 'E', 'open=B2/eB2/eB2:B2 B3 B2 B1|prev=B1/eB1/eB1:|act=B1/eB1/eB1:B1 S B1 B2 B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'clear', 'E', 'open=B2/eB2/eB2:B2 B3 B2 B1|prev=B1/eB1/eB1:|val=B1/eB1/eB1:[B1 ]B1 B2 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B2', '', 'prev', 'delcur', 'E', 'open=B2/eB2/eB2:B2 B3 B2 B1|prev=B1/eB1/eB1:|val=B2/eB2/eB2:[B1 ]B1 B2 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_prev_function()
    begin
        Cell('hand', 'B2', '', 'prev', 'read', 'F', 'open=B2/fB2:B2 B3 B2 B1|prev=B1/fB1:|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'nochg', 'F', 'open=B2/fB2:B2 B3 B2 B1|prev=B1/fB1:|val=B1/fB1:[B1 ]B1 B2 B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'noupd', 'F', 'open=B2/fB2:B2 B3 B2 B1|prev=B1/fB1:|val=B1/fB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'noupdset', 'F', 'open=B2/fB2:B2 B3 B2 B1|prev=B1/fB1:|val=B1/fT:[B1 ]B1|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'act', 'F', 'open=B2/fB2:B2 B3 B2 B1|prev=B1/fB1:|act=B1/fB1:B1 S B1 B2 B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'clear', 'F', 'open=B2/fB2:B2 B3 B2 B1|prev=B1/fB1:|val=B1/fB1:[B1 ]B1 B2 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B2', '', 'prev', 'delcur', 'F', 'open=B2/fB2:B2 B3 B2 B1|prev=B1/fB1:|val=B2/fB2:[B1 ]B1 B2 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_next_variable()
    begin
        Cell('hand', 'B2', '', 'next', 'read', 'V', 'open=B2/B2/B2:B2 B3 B2 B1|next=B3/B3/B3:|ok=B3|res=');
        Cell('hand', 'B2', '', 'next', 'nochg', 'V', 'open=B2/B2/B2:B2 B3 B2 B1|next=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3 B2 B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B2', '', 'next', 'noupd', 'V', 'open=B2/B2/B2:B2 B3 B2 B1|next=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B2', '', 'next', 'noupdset', 'V', 'open=B2/B2/B2:B2 B3 B2 B1|next=B3/B3/B3:|val=B3/T/B3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B2', '', 'next', 'act', 'V', 'open=B2/B2/B2:B2 B3 B2 B1|next=B3/B3/B3:|act=B3/B3/B3:B3 B3 S B3 B2 B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B2', '', 'next', 'clear', 'V', 'open=B2/B2/B2:B2 B3 B2 B1|next=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3 B2 B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B2', '', 'next', 'delcur', 'V', 'open=B2/B2/B2:B2 B3 B2 B1|next=B3/B3/B3:|val=B2/B2/B2:B3 [B3 ]B3 B2 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_next_expression()
    begin
        Cell('hand', 'B2', '', 'next', 'read', 'E', 'open=B2/eB2/eB2:B2 B3 B2 B1|next=B3/eB3/eB3:|ok=B3|res=');
        Cell('hand', 'B2', '', 'next', 'nochg', 'E', 'open=B2/eB2/eB2:B2 B3 B2 B1|next=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3 B2 B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B2', '', 'next', 'noupd', 'E', 'open=B2/eB2/eB2:B2 B3 B2 B1|next=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B2', '', 'next', 'noupdset', 'E', 'open=B2/eB2/eB2:B2 B3 B2 B1|next=B3/eB3/eB3:|val=B3/eT/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B2', '', 'next', 'act', 'E', 'open=B2/eB2/eB2:B2 B3 B2 B1|next=B3/eB3/eB3:|act=B3/eB3/eB3:B3 B3 S B3 B2 B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B2', '', 'next', 'clear', 'E', 'open=B2/eB2/eB2:B2 B3 B2 B1|next=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3 B2 B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B2', '', 'next', 'delcur', 'E', 'open=B2/eB2/eB2:B2 B3 B2 B1|next=B3/eB3/eB3:|val=B2/eB2/eB2:B3 [B3 ]B3 B2 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_next_function()
    begin
        Cell('hand', 'B2', '', 'next', 'read', 'F', 'open=B2/fB2:B2 B3 B2 B1|next=B3/fB3:|ok=B3|res=');
        Cell('hand', 'B2', '', 'next', 'nochg', 'F', 'open=B2/fB2:B2 B3 B2 B1|next=B3/fB3:|val=B3/fB3:B3 [B3 ]B3 B2 B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B2', '', 'next', 'noupd', 'F', 'open=B2/fB2:B2 B3 B2 B1|next=B3/fB3:|val=B3/fB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B2', '', 'next', 'noupdset', 'F', 'open=B2/fB2:B2 B3 B2 B1|next=B3/fB3:|val=B3/fT:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B2', '', 'next', 'act', 'F', 'open=B2/fB2:B2 B3 B2 B1|next=B3/fB3:|act=B3/fB3:B3 B3 S B3 B2 B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B2', '', 'next', 'clear', 'F', 'open=B2/fB2:B2 B3 B2 B1|next=B3/fB3:|val=B3/fB3:B3 [B3 ]B3 B2 B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B2', '', 'next', 'delcur', 'F', 'open=B2/fB2:B2 B3 B2 B1|next=B3/fB3:|val=B2/fB2:B3 [B3 ]B3 B2 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_first_variable()
    begin
        Cell('hand', 'B2', 'first', '', 'read', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', 'first', '', 'nochg', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|val=B2/B2/B2:B2 [B2 ]B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', 'first', '', 'noupd', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|val=B2/B2/B2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B2', 'first', '', 'noupdset', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|val=B2/T/B2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B2', 'first', '', 'act', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|act=B2/B2/B2:B2 B2 S B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', 'first', '', 'clear', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|val=B2/B2/B2:B2 [B2 ]B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B2', 'first', '', 'delcur', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|val=B3/B3/B3:B2 [B2 ]B2 B3 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_first_expression()
    begin
        Cell('hand', 'B2', 'first', '', 'read', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', 'first', '', 'nochg', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|val=B2/eB2/eB2:B2 [B2 ]B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', 'first', '', 'noupd', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|val=B2/eB2/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B2', 'first', '', 'noupdset', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|val=B2/eT/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B2', 'first', '', 'act', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|act=B2/eB2/eB2:B2 B2 S B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', 'first', '', 'clear', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|val=B2/eB2/eB2:B2 [B2 ]B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B2', 'first', '', 'delcur', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|val=B3/eB3/eB3:B2 [B2 ]B2 B3 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_first_function()
    begin
        Cell('hand', 'B2', 'first', '', 'read', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', 'first', '', 'nochg', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|val=B2/fB2:B2 [B2 ]B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', 'first', '', 'noupd', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|val=B2/fB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B2', 'first', '', 'noupdset', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|val=B2/fT:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B2', 'first', '', 'act', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|act=B2/fB2:B2 B2 S B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', 'first', '', 'clear', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|val=B2/fB2:B2 [B2 ]B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B2', 'first', '', 'delcur', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|val=B3/fB3:B2 [B2 ]B2 B3 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_first_prev_variable()
    begin
        Cell('hand', 'B2', 'first', 'prev', 'read', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|prev=B1/B1/B1:|ok=|res=');
        Cell('hand', 'B2', 'first', 'prev', 'nochg', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|prev=B1/B1/B1:|val=B1/B1/B1:[B1 ]B1 B2 B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B2', 'first', 'prev', 'noupd', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|prev=B1/B1/B1:|val=B1/B1/B1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B2', 'first', 'prev', 'noupdset', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|prev=B1/B1/B1:|val=B1/T/B1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B2', 'first', 'prev', 'act', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|prev=B1/B1/B1:|act=B1/B1/B1:B1 S B1 B2 B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B2', 'first', 'prev', 'clear', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|prev=B1/B1/B1:|val=B1/B1/B1:[B1 ]B1 B2 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B2', 'first', 'prev', 'delcur', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|prev=B1/B1/B1:|val=B2/B2/B2:[B1 ]B1 B2 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_first_prev_expression()
    begin
        Cell('hand', 'B2', 'first', 'prev', 'read', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|prev=B1/eB1/eB1:|ok=|res=');
        Cell('hand', 'B2', 'first', 'prev', 'nochg', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|prev=B1/eB1/eB1:|val=B1/eB1/eB1:[B1 ]B1 B2 B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B2', 'first', 'prev', 'noupd', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|prev=B1/eB1/eB1:|val=B1/eB1/eB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B2', 'first', 'prev', 'noupdset', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|prev=B1/eB1/eB1:|val=B1/eT/eB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B2', 'first', 'prev', 'act', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|prev=B1/eB1/eB1:|act=B1/eB1/eB1:B1 S B1 B2 B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B2', 'first', 'prev', 'clear', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|prev=B1/eB1/eB1:|val=B1/eB1/eB1:[B1 ]B1 B2 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B2', 'first', 'prev', 'delcur', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|prev=B1/eB1/eB1:|val=B2/eB2/eB2:[B1 ]B1 B2 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_first_prev_function()
    begin
        Cell('hand', 'B2', 'first', 'prev', 'read', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|prev=B1/fB1:|ok=|res=');
        Cell('hand', 'B2', 'first', 'prev', 'nochg', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|prev=B1/fB1:|val=B1/fB1:[B1 ]B1 B2 B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B2', 'first', 'prev', 'noupd', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|prev=B1/fB1:|val=B1/fB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B2', 'first', 'prev', 'noupdset', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|prev=B1/fB1:|val=B1/fT:[B1 ]B1|ok=|res=');
        Cell('hand', 'B2', 'first', 'prev', 'act', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|prev=B1/fB1:|act=B1/fB1:B1 S B1 B2 B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B2', 'first', 'prev', 'clear', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|prev=B1/fB1:|val=B1/fB1:[B1 ]B1 B2 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B2', 'first', 'prev', 'delcur', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|prev=B1/fB1:|val=B2/fB2:[B1 ]B1 B2 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_first_next_variable()
    begin
        Cell('hand', 'B2', 'first', 'next', 'read', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|next=B3/B3/B3:|ok=B3|res=');
        Cell('hand', 'B2', 'first', 'next', 'nochg', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|next=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3 B2 B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B2', 'first', 'next', 'noupd', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|next=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B2', 'first', 'next', 'noupdset', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|next=B3/B3/B3:|val=B3/T/B3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B2', 'first', 'next', 'act', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|next=B3/B3/B3:|act=B3/B3/B3:B3 B3 S B3 B2 B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B2', 'first', 'next', 'clear', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|next=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3 B2 B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B2', 'first', 'next', 'delcur', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|next=B3/B3/B3:|val=B2/B2/B2:B3 [B3 ]B3 B2 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_first_next_expression()
    begin
        Cell('hand', 'B2', 'first', 'next', 'read', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|next=B3/eB3/eB3:|ok=B3|res=');
        Cell('hand', 'B2', 'first', 'next', 'nochg', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|next=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3 B2 B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B2', 'first', 'next', 'noupd', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|next=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B2', 'first', 'next', 'noupdset', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|next=B3/eB3/eB3:|val=B3/eT/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B2', 'first', 'next', 'act', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|next=B3/eB3/eB3:|act=B3/eB3/eB3:B3 B3 S B3 B2 B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B2', 'first', 'next', 'clear', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|next=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3 B2 B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B2', 'first', 'next', 'delcur', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|next=B3/eB3/eB3:|val=B2/eB2/eB2:B3 [B3 ]B3 B2 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_first_next_function()
    begin
        Cell('hand', 'B2', 'first', 'next', 'read', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|next=B3/fB3:|ok=B3|res=');
        Cell('hand', 'B2', 'first', 'next', 'nochg', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|next=B3/fB3:|val=B3/fB3:B3 [B3 ]B3 B2 B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B2', 'first', 'next', 'noupd', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|next=B3/fB3:|val=B3/fB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B2', 'first', 'next', 'noupdset', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|next=B3/fB3:|val=B3/fT:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B2', 'first', 'next', 'act', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|next=B3/fB3:|act=B3/fB3:B3 B3 S B3 B2 B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B2', 'first', 'next', 'clear', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|next=B3/fB3:|val=B3/fB3:B3 [B3 ]B3 B2 B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B2', 'first', 'next', 'delcur', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|next=B3/fB3:|val=B2/fB2:B3 [B3 ]B3 B2 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_last_variable()
    begin
        Cell('hand', 'B2', 'last', '', 'read', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', 'last', '', 'nochg', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|val=B2/B2/B2:B2 [B2 ]B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', 'last', '', 'noupd', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|val=B2/B2/B2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B2', 'last', '', 'noupdset', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|val=B2/T/B2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B2', 'last', '', 'act', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|act=B2/B2/B2:B2 B2 S B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', 'last', '', 'clear', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|val=B2/B2/B2:B2 [B2 ]B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B2', 'last', '', 'delcur', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|val=B3/B3/B3:B2 [B2 ]B2 B3 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_last_expression()
    begin
        Cell('hand', 'B2', 'last', '', 'read', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', 'last', '', 'nochg', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|val=B2/eB2/eB2:B2 [B2 ]B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', 'last', '', 'noupd', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|val=B2/eB2/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B2', 'last', '', 'noupdset', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|val=B2/eT/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B2', 'last', '', 'act', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|act=B2/eB2/eB2:B2 B2 S B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', 'last', '', 'clear', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|val=B2/eB2/eB2:B2 [B2 ]B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B2', 'last', '', 'delcur', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|val=B3/eB3/eB3:B2 [B2 ]B2 B3 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_last_function()
    begin
        Cell('hand', 'B2', 'last', '', 'read', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', 'last', '', 'nochg', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|val=B2/fB2:B2 [B2 ]B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', 'last', '', 'noupd', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|val=B2/fB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B2', 'last', '', 'noupdset', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|val=B2/fT:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B2', 'last', '', 'act', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|act=B2/fB2:B2 B2 S B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', 'last', '', 'clear', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|val=B2/fB2:B2 [B2 ]B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B2', 'last', '', 'delcur', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|val=B3/fB3:B2 [B2 ]B2 B3 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_last_prev_variable()
    begin
        Cell('hand', 'B2', 'last', 'prev', 'read', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|prev=B1/B1/B1:|ok=|res=');
        Cell('hand', 'B2', 'last', 'prev', 'nochg', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|prev=B1/B1/B1:|val=B1/B1/B1:[B1 ]B1 B2 B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B2', 'last', 'prev', 'noupd', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|prev=B1/B1/B1:|val=B1/B1/B1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B2', 'last', 'prev', 'noupdset', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|prev=B1/B1/B1:|val=B1/T/B1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B2', 'last', 'prev', 'act', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|prev=B1/B1/B1:|act=B1/B1/B1:B1 S B1 B2 B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B2', 'last', 'prev', 'clear', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|prev=B1/B1/B1:|val=B1/B1/B1:[B1 ]B1 B2 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B2', 'last', 'prev', 'delcur', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|prev=B1/B1/B1:|val=B2/B2/B2:[B1 ]B1 B2 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_last_prev_expression()
    begin
        Cell('hand', 'B2', 'last', 'prev', 'read', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|prev=B1/eB1/eB1:|ok=|res=');
        Cell('hand', 'B2', 'last', 'prev', 'nochg', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|prev=B1/eB1/eB1:|val=B1/eB1/eB1:[B1 ]B1 B2 B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B2', 'last', 'prev', 'noupd', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|prev=B1/eB1/eB1:|val=B1/eB1/eB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B2', 'last', 'prev', 'noupdset', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|prev=B1/eB1/eB1:|val=B1/eT/eB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B2', 'last', 'prev', 'act', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|prev=B1/eB1/eB1:|act=B1/eB1/eB1:B1 S B1 B2 B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B2', 'last', 'prev', 'clear', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|prev=B1/eB1/eB1:|val=B1/eB1/eB1:[B1 ]B1 B2 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B2', 'last', 'prev', 'delcur', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|prev=B1/eB1/eB1:|val=B2/eB2/eB2:[B1 ]B1 B2 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_last_prev_function()
    begin
        Cell('hand', 'B2', 'last', 'prev', 'read', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|prev=B1/fB1:|ok=|res=');
        Cell('hand', 'B2', 'last', 'prev', 'nochg', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|prev=B1/fB1:|val=B1/fB1:[B1 ]B1 B2 B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B2', 'last', 'prev', 'noupd', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|prev=B1/fB1:|val=B1/fB1:[B1 ]B1|ok=|res=');
        Cell('hand', 'B2', 'last', 'prev', 'noupdset', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|prev=B1/fB1:|val=B1/fT:[B1 ]B1|ok=|res=');
        Cell('hand', 'B2', 'last', 'prev', 'act', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|prev=B1/fB1:|act=B1/fB1:B1 S B1 B2 B1 B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B2', 'last', 'prev', 'clear', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|prev=B1/fB1:|val=B1/fB1:[B1 ]B1 B2 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('hand', 'B2', 'last', 'prev', 'delcur', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|prev=B1/fB1:|val=B2/fB2:[B1 ]B1 B2 B2 B3 B2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_last_next_variable()
    begin
        Cell('hand', 'B2', 'last', 'next', 'read', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|next=B3/B3/B3:|ok=B3|res=');
        Cell('hand', 'B2', 'last', 'next', 'nochg', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|next=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3 B2 B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B2', 'last', 'next', 'noupd', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|next=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B2', 'last', 'next', 'noupdset', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|next=B3/B3/B3:|val=B3/T/B3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B2', 'last', 'next', 'act', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|next=B3/B3/B3:|act=B3/B3/B3:B3 B3 S B3 B2 B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B2', 'last', 'next', 'clear', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|next=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3 B2 B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B2', 'last', 'next', 'delcur', 'V', 'open=B2/B2/B2:B2 B2 B3 B2 B1|next=B3/B3/B3:|val=B2/B2/B2:B3 [B3 ]B3 B2 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_last_next_expression()
    begin
        Cell('hand', 'B2', 'last', 'next', 'read', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|next=B3/eB3/eB3:|ok=B3|res=');
        Cell('hand', 'B2', 'last', 'next', 'nochg', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|next=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3 B2 B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B2', 'last', 'next', 'noupd', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|next=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B2', 'last', 'next', 'noupdset', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|next=B3/eB3/eB3:|val=B3/eT/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B2', 'last', 'next', 'act', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|next=B3/eB3/eB3:|act=B3/eB3/eB3:B3 B3 S B3 B2 B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B2', 'last', 'next', 'clear', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|next=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3 B2 B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B2', 'last', 'next', 'delcur', 'E', 'open=B2/eB2/eB2:B2 B2 B3 B2 B1|next=B3/eB3/eB3:|val=B2/eB2/eB2:B3 [B3 ]B3 B2 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_last_next_function()
    begin
        Cell('hand', 'B2', 'last', 'next', 'read', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|next=B3/fB3:|ok=B3|res=');
        Cell('hand', 'B2', 'last', 'next', 'nochg', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|next=B3/fB3:|val=B3/fB3:B3 [B3 ]B3 B2 B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B2', 'last', 'next', 'noupd', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|next=B3/fB3:|val=B3/fB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B2', 'last', 'next', 'noupdset', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|next=B3/fB3:|val=B3/fT:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B2', 'last', 'next', 'act', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|next=B3/fB3:|act=B3/fB3:B3 B3 S B3 B2 B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B2', 'last', 'next', 'clear', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|next=B3/fB3:|val=B3/fB3:B3 [B3 ]B3 B2 B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B2', 'last', 'next', 'delcur', 'F', 'open=B2/fB2:B2 B2 B3 B2 B1|next=B3/fB3:|val=B2/fB2:B3 [B3 ]B3 B2 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_variable()
    begin
        Cell('hand', 'B3', '', '', 'read', 'V', 'open=B3/B3/B3:B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', '', 'nochg', 'V', 'open=B3/B3/B3:B3 B2 B1|val=B3/B3/B3:B3 [B3 ]B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', '', 'noupd', 'V', 'open=B3/B3/B3:B3 B2 B1|val=B3/B3/B3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', '', '', 'noupdset', 'V', 'open=B3/B3/B3:B3 B2 B1|val=B3/T/B3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', '', '', 'act', 'V', 'open=B3/B3/B3:B3 B2 B1|act=B3/B3/B3:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', '', 'clear', 'V', 'open=B3/B3/B3:B3 B2 B1|val=B3/B3/B3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B3', '', '', 'delcur', 'V', 'open=B3/B3/B3:B3 B2 B1|val=B2/B2/B2:B3 [B3 ]B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_expression()
    begin
        Cell('hand', 'B3', '', '', 'read', 'E', 'open=B3/eB3/eB3:B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', '', 'nochg', 'E', 'open=B3/eB3/eB3:B3 B2 B1|val=B3/eB3/eB3:B3 [B3 ]B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', '', 'noupd', 'E', 'open=B3/eB3/eB3:B3 B2 B1|val=B3/eB3/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', '', '', 'noupdset', 'E', 'open=B3/eB3/eB3:B3 B2 B1|val=B3/eT/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', '', '', 'act', 'E', 'open=B3/eB3/eB3:B3 B2 B1|act=B3/eB3/eB3:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', '', 'clear', 'E', 'open=B3/eB3/eB3:B3 B2 B1|val=B3/eB3/eB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B3', '', '', 'delcur', 'E', 'open=B3/eB3/eB3:B3 B2 B1|val=B2/eB2/eB2:B3 [B3 ]B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_function()
    begin
        Cell('hand', 'B3', '', '', 'read', 'F', 'open=B3/fB3:B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', '', 'nochg', 'F', 'open=B3/fB3:B3 B2 B1|val=B3/fB3:B3 [B3 ]B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', '', 'noupd', 'F', 'open=B3/fB3:B3 B2 B1|val=B3/fB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', '', '', 'noupdset', 'F', 'open=B3/fB3:B3 B2 B1|val=B3/fT:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', '', '', 'act', 'F', 'open=B3/fB3:B3 B2 B1|act=B3/fB3:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', '', 'clear', 'F', 'open=B3/fB3:B3 B2 B1|val=B3/fB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B3', '', '', 'delcur', 'F', 'open=B3/fB3:B3 B2 B1|val=B2/fB2:B3 [B3 ]B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_prev_variable()
    begin
        Cell('hand', 'B3', '', 'prev', 'read', 'V', 'open=B3/B3/B3:B3 B2 B1|prev=B2/B2/B2:|ok=B2|res=');
        Cell('hand', 'B3', '', 'prev', 'nochg', 'V', 'open=B3/B3/B3:B3 B2 B1|prev=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B3', '', 'prev', 'noupd', 'V', 'open=B3/B3/B3:B3 B2 B1|prev=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B3', '', 'prev', 'noupdset', 'V', 'open=B3/B3/B3:B3 B2 B1|prev=B2/B2/B2:|val=B2/T/B2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B3', '', 'prev', 'act', 'V', 'open=B3/B3/B3:B3 B2 B1|prev=B2/B2/B2:|act=B2/B2/B2:B2 B2 S B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B3', '', 'prev', 'clear', 'V', 'open=B3/B3/B3:B3 B2 B1|prev=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B3', '', 'prev', 'delcur', 'V', 'open=B3/B3/B3:B3 B2 B1|prev=B2/B2/B2:|val=B3/B3/B3:B2 [B2 ]B2 B3 B3 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_prev_expression()
    begin
        Cell('hand', 'B3', '', 'prev', 'read', 'E', 'open=B3/eB3/eB3:B3 B2 B1|prev=B2/eB2/eB2:|ok=B2|res=');
        Cell('hand', 'B3', '', 'prev', 'nochg', 'E', 'open=B3/eB3/eB3:B3 B2 B1|prev=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B3', '', 'prev', 'noupd', 'E', 'open=B3/eB3/eB3:B3 B2 B1|prev=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B3', '', 'prev', 'noupdset', 'E', 'open=B3/eB3/eB3:B3 B2 B1|prev=B2/eB2/eB2:|val=B2/eT/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B3', '', 'prev', 'act', 'E', 'open=B3/eB3/eB3:B3 B2 B1|prev=B2/eB2/eB2:|act=B2/eB2/eB2:B2 B2 S B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B3', '', 'prev', 'clear', 'E', 'open=B3/eB3/eB3:B3 B2 B1|prev=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B3', '', 'prev', 'delcur', 'E', 'open=B3/eB3/eB3:B3 B2 B1|prev=B2/eB2/eB2:|val=B3/eB3/eB3:B2 [B2 ]B2 B3 B3 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_prev_function()
    begin
        Cell('hand', 'B3', '', 'prev', 'read', 'F', 'open=B3/fB3:B3 B2 B1|prev=B2/fB2:|ok=B2|res=');
        Cell('hand', 'B3', '', 'prev', 'nochg', 'F', 'open=B3/fB3:B3 B2 B1|prev=B2/fB2:|val=B2/fB2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B3', '', 'prev', 'noupd', 'F', 'open=B3/fB3:B3 B2 B1|prev=B2/fB2:|val=B2/fB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B3', '', 'prev', 'noupdset', 'F', 'open=B3/fB3:B3 B2 B1|prev=B2/fB2:|val=B2/fT:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B3', '', 'prev', 'act', 'F', 'open=B3/fB3:B3 B2 B1|prev=B2/fB2:|act=B2/fB2:B2 B2 S B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B3', '', 'prev', 'clear', 'F', 'open=B3/fB3:B3 B2 B1|prev=B2/fB2:|val=B2/fB2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B3', '', 'prev', 'delcur', 'F', 'open=B3/fB3:B3 B2 B1|prev=B2/fB2:|val=B3/fB3:B2 [B2 ]B2 B3 B3 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_next_variable()
    begin
        Cell('hand', 'B3', '', 'next', 'read', 'V', 'open=B3/B3/B3:B3 B2 B1|next no=B3/B3/B3:|ok=B3|res=');
        Cell('hand', 'B3', '', 'next', 'nochg', 'V', 'open=B3/B3/B3:B3 B2 B1|next no=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', 'next', 'noupd', 'V', 'open=B3/B3/B3:B3 B2 B1|next no=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', '', 'next', 'noupdset', 'V', 'open=B3/B3/B3:B3 B2 B1|next no=B3/B3/B3:|val=B3/T/B3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', '', 'next', 'act', 'V', 'open=B3/B3/B3:B3 B2 B1|next no=B3/B3/B3:|act=B3/B3/B3:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', 'next', 'clear', 'V', 'open=B3/B3/B3:B3 B2 B1|next no=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B3', '', 'next', 'delcur', 'V', 'open=B3/B3/B3:B3 B2 B1|next no=B3/B3/B3:|val=B2/B2/B2:B3 [B3 ]B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_next_expression()
    begin
        Cell('hand', 'B3', '', 'next', 'read', 'E', 'open=B3/eB3/eB3:B3 B2 B1|next no=B3/eB3/eB3:|ok=B3|res=');
        Cell('hand', 'B3', '', 'next', 'nochg', 'E', 'open=B3/eB3/eB3:B3 B2 B1|next no=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', 'next', 'noupd', 'E', 'open=B3/eB3/eB3:B3 B2 B1|next no=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', '', 'next', 'noupdset', 'E', 'open=B3/eB3/eB3:B3 B2 B1|next no=B3/eB3/eB3:|val=B3/eT/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', '', 'next', 'act', 'E', 'open=B3/eB3/eB3:B3 B2 B1|next no=B3/eB3/eB3:|act=B3/eB3/eB3:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', 'next', 'clear', 'E', 'open=B3/eB3/eB3:B3 B2 B1|next no=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B3', '', 'next', 'delcur', 'E', 'open=B3/eB3/eB3:B3 B2 B1|next no=B3/eB3/eB3:|val=B2/eB2/eB2:B3 [B3 ]B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_next_function()
    begin
        Cell('hand', 'B3', '', 'next', 'read', 'F', 'open=B3/fB3:B3 B2 B1|next no=B3/fB3:|ok=B3|res=');
        Cell('hand', 'B3', '', 'next', 'nochg', 'F', 'open=B3/fB3:B3 B2 B1|next no=B3/fB3:|val=B3/fB3:B3 [B3 ]B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', 'next', 'noupd', 'F', 'open=B3/fB3:B3 B2 B1|next no=B3/fB3:|val=B3/fB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', '', 'next', 'noupdset', 'F', 'open=B3/fB3:B3 B2 B1|next no=B3/fB3:|val=B3/fT:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', '', 'next', 'act', 'F', 'open=B3/fB3:B3 B2 B1|next no=B3/fB3:|act=B3/fB3:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', 'next', 'clear', 'F', 'open=B3/fB3:B3 B2 B1|next no=B3/fB3:|val=B3/fB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B3', '', 'next', 'delcur', 'F', 'open=B3/fB3:B3 B2 B1|next no=B3/fB3:|val=B2/fB2:B3 [B3 ]B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_first_variable()
    begin
        Cell('hand', 'B3', 'first', '', 'read', 'V', 'open=B3/B3/B3:B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'first', '', 'nochg', 'V', 'open=B3/B3/B3:B3 B3 B2 B1|val=B3/B3/B3:B3 [B3 ]B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'first', '', 'noupd', 'V', 'open=B3/B3/B3:B3 B3 B2 B1|val=B3/B3/B3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'first', '', 'noupdset', 'V', 'open=B3/B3/B3:B3 B3 B2 B1|val=B3/T/B3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'first', '', 'act', 'V', 'open=B3/B3/B3:B3 B3 B2 B1|act=B3/B3/B3:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'first', '', 'clear', 'V', 'open=B3/B3/B3:B3 B3 B2 B1|val=B3/B3/B3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B3', 'first', '', 'delcur', 'V', 'open=B3/B3/B3:B3 B3 B2 B1|val=B2/B2/B2:B3 [B3 ]B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_first_expression()
    begin
        Cell('hand', 'B3', 'first', '', 'read', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'first', '', 'nochg', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1|val=B3/eB3/eB3:B3 [B3 ]B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'first', '', 'noupd', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1|val=B3/eB3/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'first', '', 'noupdset', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1|val=B3/eT/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'first', '', 'act', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1|act=B3/eB3/eB3:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'first', '', 'clear', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1|val=B3/eB3/eB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B3', 'first', '', 'delcur', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1|val=B2/eB2/eB2:B3 [B3 ]B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_first_function()
    begin
        Cell('hand', 'B3', 'first', '', 'read', 'F', 'open=B3/fB3:B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'first', '', 'nochg', 'F', 'open=B3/fB3:B3 B3 B2 B1|val=B3/fB3:B3 [B3 ]B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'first', '', 'noupd', 'F', 'open=B3/fB3:B3 B3 B2 B1|val=B3/fB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'first', '', 'noupdset', 'F', 'open=B3/fB3:B3 B3 B2 B1|val=B3/fT:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'first', '', 'act', 'F', 'open=B3/fB3:B3 B3 B2 B1|act=B3/fB3:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'first', '', 'clear', 'F', 'open=B3/fB3:B3 B3 B2 B1|val=B3/fB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B3', 'first', '', 'delcur', 'F', 'open=B3/fB3:B3 B3 B2 B1|val=B2/fB2:B3 [B3 ]B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_first_prev_variable()
    begin
        Cell('hand', 'B3', 'first', 'prev', 'read', 'V', 'open=B3/B3/B3:B3 B3 B2 B1|prev=B2/B2/B2:|ok=B2|res=');
        Cell('hand', 'B3', 'first', 'prev', 'nochg', 'V', 'open=B3/B3/B3:B3 B3 B2 B1|prev=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B3', 'first', 'prev', 'noupd', 'V', 'open=B3/B3/B3:B3 B3 B2 B1|prev=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B3', 'first', 'prev', 'noupdset', 'V', 'open=B3/B3/B3:B3 B3 B2 B1|prev=B2/B2/B2:|val=B2/T/B2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B3', 'first', 'prev', 'act', 'V', 'open=B3/B3/B3:B3 B3 B2 B1|prev=B2/B2/B2:|act=B2/B2/B2:B2 B2 S B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B3', 'first', 'prev', 'clear', 'V', 'open=B3/B3/B3:B3 B3 B2 B1|prev=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B3', 'first', 'prev', 'delcur', 'V', 'open=B3/B3/B3:B3 B3 B2 B1|prev=B2/B2/B2:|val=B3/B3/B3:B2 [B2 ]B2 B3 B3 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_first_prev_expression()
    begin
        Cell('hand', 'B3', 'first', 'prev', 'read', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1|prev=B2/eB2/eB2:|ok=B2|res=');
        Cell('hand', 'B3', 'first', 'prev', 'nochg', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1|prev=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B3', 'first', 'prev', 'noupd', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1|prev=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B3', 'first', 'prev', 'noupdset', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1|prev=B2/eB2/eB2:|val=B2/eT/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B3', 'first', 'prev', 'act', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1|prev=B2/eB2/eB2:|act=B2/eB2/eB2:B2 B2 S B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B3', 'first', 'prev', 'clear', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1|prev=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B3', 'first', 'prev', 'delcur', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1|prev=B2/eB2/eB2:|val=B3/eB3/eB3:B2 [B2 ]B2 B3 B3 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_first_prev_function()
    begin
        Cell('hand', 'B3', 'first', 'prev', 'read', 'F', 'open=B3/fB3:B3 B3 B2 B1|prev=B2/fB2:|ok=B2|res=');
        Cell('hand', 'B3', 'first', 'prev', 'nochg', 'F', 'open=B3/fB3:B3 B3 B2 B1|prev=B2/fB2:|val=B2/fB2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B3', 'first', 'prev', 'noupd', 'F', 'open=B3/fB3:B3 B3 B2 B1|prev=B2/fB2:|val=B2/fB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B3', 'first', 'prev', 'noupdset', 'F', 'open=B3/fB3:B3 B3 B2 B1|prev=B2/fB2:|val=B2/fT:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B3', 'first', 'prev', 'act', 'F', 'open=B3/fB3:B3 B3 B2 B1|prev=B2/fB2:|act=B2/fB2:B2 B2 S B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B3', 'first', 'prev', 'clear', 'F', 'open=B3/fB3:B3 B3 B2 B1|prev=B2/fB2:|val=B2/fB2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B3', 'first', 'prev', 'delcur', 'F', 'open=B3/fB3:B3 B3 B2 B1|prev=B2/fB2:|val=B3/fB3:B2 [B2 ]B2 B3 B3 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_first_next_variable()
    begin
        Cell('hand', 'B3', 'first', 'next', 'read', 'V', 'open=B3/B3/B3:B3 B3 B2 B1|next no=B3/B3/B3:|ok=B3|res=');
        Cell('hand', 'B3', 'first', 'next', 'nochg', 'V', 'open=B3/B3/B3:B3 B3 B2 B1|next no=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'first', 'next', 'noupd', 'V', 'open=B3/B3/B3:B3 B3 B2 B1|next no=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'first', 'next', 'noupdset', 'V', 'open=B3/B3/B3:B3 B3 B2 B1|next no=B3/B3/B3:|val=B3/T/B3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'first', 'next', 'act', 'V', 'open=B3/B3/B3:B3 B3 B2 B1|next no=B3/B3/B3:|act=B3/B3/B3:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'first', 'next', 'clear', 'V', 'open=B3/B3/B3:B3 B3 B2 B1|next no=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B3', 'first', 'next', 'delcur', 'V', 'open=B3/B3/B3:B3 B3 B2 B1|next no=B3/B3/B3:|val=B2/B2/B2:B3 [B3 ]B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_first_next_expression()
    begin
        Cell('hand', 'B3', 'first', 'next', 'read', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1|next no=B3/eB3/eB3:|ok=B3|res=');
        Cell('hand', 'B3', 'first', 'next', 'nochg', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1|next no=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'first', 'next', 'noupd', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1|next no=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'first', 'next', 'noupdset', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1|next no=B3/eB3/eB3:|val=B3/eT/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'first', 'next', 'act', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1|next no=B3/eB3/eB3:|act=B3/eB3/eB3:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'first', 'next', 'clear', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1|next no=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B3', 'first', 'next', 'delcur', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1|next no=B3/eB3/eB3:|val=B2/eB2/eB2:B3 [B3 ]B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_first_next_function()
    begin
        Cell('hand', 'B3', 'first', 'next', 'read', 'F', 'open=B3/fB3:B3 B3 B2 B1|next no=B3/fB3:|ok=B3|res=');
        Cell('hand', 'B3', 'first', 'next', 'nochg', 'F', 'open=B3/fB3:B3 B3 B2 B1|next no=B3/fB3:|val=B3/fB3:B3 [B3 ]B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'first', 'next', 'noupd', 'F', 'open=B3/fB3:B3 B3 B2 B1|next no=B3/fB3:|val=B3/fB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'first', 'next', 'noupdset', 'F', 'open=B3/fB3:B3 B3 B2 B1|next no=B3/fB3:|val=B3/fT:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'first', 'next', 'act', 'F', 'open=B3/fB3:B3 B3 B2 B1|next no=B3/fB3:|act=B3/fB3:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'first', 'next', 'clear', 'F', 'open=B3/fB3:B3 B3 B2 B1|next no=B3/fB3:|val=B3/fB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B3', 'first', 'next', 'delcur', 'F', 'open=B3/fB3:B3 B3 B2 B1|next no=B3/fB3:|val=B2/fB2:B3 [B3 ]B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_last_variable()
    begin
        Cell('hand', 'B3', 'last', '', 'read', 'V', 'open=B3/B3/B3:B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'last', '', 'nochg', 'V', 'open=B3/B3/B3:B3 B2 B1|val=B3/B3/B3:B3 [B3 ]B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'last', '', 'noupd', 'V', 'open=B3/B3/B3:B3 B2 B1|val=B3/B3/B3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'last', '', 'noupdset', 'V', 'open=B3/B3/B3:B3 B2 B1|val=B3/T/B3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'last', '', 'act', 'V', 'open=B3/B3/B3:B3 B2 B1|act=B3/B3/B3:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'last', '', 'clear', 'V', 'open=B3/B3/B3:B3 B2 B1|val=B3/B3/B3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B3', 'last', '', 'delcur', 'V', 'open=B3/B3/B3:B3 B2 B1|val=B2/B2/B2:B3 [B3 ]B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_last_expression()
    begin
        Cell('hand', 'B3', 'last', '', 'read', 'E', 'open=B3/eB3/eB3:B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'last', '', 'nochg', 'E', 'open=B3/eB3/eB3:B3 B2 B1|val=B3/eB3/eB3:B3 [B3 ]B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'last', '', 'noupd', 'E', 'open=B3/eB3/eB3:B3 B2 B1|val=B3/eB3/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'last', '', 'noupdset', 'E', 'open=B3/eB3/eB3:B3 B2 B1|val=B3/eT/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'last', '', 'act', 'E', 'open=B3/eB3/eB3:B3 B2 B1|act=B3/eB3/eB3:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'last', '', 'clear', 'E', 'open=B3/eB3/eB3:B3 B2 B1|val=B3/eB3/eB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B3', 'last', '', 'delcur', 'E', 'open=B3/eB3/eB3:B3 B2 B1|val=B2/eB2/eB2:B3 [B3 ]B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_last_function()
    begin
        Cell('hand', 'B3', 'last', '', 'read', 'F', 'open=B3/fB3:B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'last', '', 'nochg', 'F', 'open=B3/fB3:B3 B2 B1|val=B3/fB3:B3 [B3 ]B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'last', '', 'noupd', 'F', 'open=B3/fB3:B3 B2 B1|val=B3/fB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'last', '', 'noupdset', 'F', 'open=B3/fB3:B3 B2 B1|val=B3/fT:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'last', '', 'act', 'F', 'open=B3/fB3:B3 B2 B1|act=B3/fB3:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'last', '', 'clear', 'F', 'open=B3/fB3:B3 B2 B1|val=B3/fB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B3', 'last', '', 'delcur', 'F', 'open=B3/fB3:B3 B2 B1|val=B2/fB2:B3 [B3 ]B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_last_prev_variable()
    begin
        Cell('hand', 'B3', 'last', 'prev', 'read', 'V', 'open=B3/B3/B3:B3 B2 B1|prev=B2/B2/B2:|ok=B2|res=');
        Cell('hand', 'B3', 'last', 'prev', 'nochg', 'V', 'open=B3/B3/B3:B3 B2 B1|prev=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B3', 'last', 'prev', 'noupd', 'V', 'open=B3/B3/B3:B3 B2 B1|prev=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B3', 'last', 'prev', 'noupdset', 'V', 'open=B3/B3/B3:B3 B2 B1|prev=B2/B2/B2:|val=B2/T/B2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B3', 'last', 'prev', 'act', 'V', 'open=B3/B3/B3:B3 B2 B1|prev=B2/B2/B2:|act=B2/B2/B2:B2 B2 S B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B3', 'last', 'prev', 'clear', 'V', 'open=B3/B3/B3:B3 B2 B1|prev=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B3', 'last', 'prev', 'delcur', 'V', 'open=B3/B3/B3:B3 B2 B1|prev=B2/B2/B2:|val=B3/B3/B3:B2 [B2 ]B2 B3 B3 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_last_prev_expression()
    begin
        Cell('hand', 'B3', 'last', 'prev', 'read', 'E', 'open=B3/eB3/eB3:B3 B2 B1|prev=B2/eB2/eB2:|ok=B2|res=');
        Cell('hand', 'B3', 'last', 'prev', 'nochg', 'E', 'open=B3/eB3/eB3:B3 B2 B1|prev=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B3', 'last', 'prev', 'noupd', 'E', 'open=B3/eB3/eB3:B3 B2 B1|prev=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B3', 'last', 'prev', 'noupdset', 'E', 'open=B3/eB3/eB3:B3 B2 B1|prev=B2/eB2/eB2:|val=B2/eT/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B3', 'last', 'prev', 'act', 'E', 'open=B3/eB3/eB3:B3 B2 B1|prev=B2/eB2/eB2:|act=B2/eB2/eB2:B2 B2 S B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B3', 'last', 'prev', 'clear', 'E', 'open=B3/eB3/eB3:B3 B2 B1|prev=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B3', 'last', 'prev', 'delcur', 'E', 'open=B3/eB3/eB3:B3 B2 B1|prev=B2/eB2/eB2:|val=B3/eB3/eB3:B2 [B2 ]B2 B3 B3 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_last_prev_function()
    begin
        Cell('hand', 'B3', 'last', 'prev', 'read', 'F', 'open=B3/fB3:B3 B2 B1|prev=B2/fB2:|ok=B2|res=');
        Cell('hand', 'B3', 'last', 'prev', 'nochg', 'F', 'open=B3/fB3:B3 B2 B1|prev=B2/fB2:|val=B2/fB2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B3', 'last', 'prev', 'noupd', 'F', 'open=B3/fB3:B3 B2 B1|prev=B2/fB2:|val=B2/fB2:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B3', 'last', 'prev', 'noupdset', 'F', 'open=B3/fB3:B3 B2 B1|prev=B2/fB2:|val=B2/fT:B2 [B2 ]B2|ok=|res=');
        Cell('hand', 'B3', 'last', 'prev', 'act', 'F', 'open=B3/fB3:B3 B2 B1|prev=B2/fB2:|act=B2/fB2:B2 B2 S B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B3', 'last', 'prev', 'clear', 'F', 'open=B3/fB3:B3 B2 B1|prev=B2/fB2:|val=B2/fB2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('hand', 'B3', 'last', 'prev', 'delcur', 'F', 'open=B3/fB3:B3 B2 B1|prev=B2/fB2:|val=B3/fB3:B2 [B2 ]B2 B3 B3 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_last_next_variable()
    begin
        Cell('hand', 'B3', 'last', 'next', 'read', 'V', 'open=B3/B3/B3:B3 B2 B1|next no=B3/B3/B3:|ok=B3|res=');
        Cell('hand', 'B3', 'last', 'next', 'nochg', 'V', 'open=B3/B3/B3:B3 B2 B1|next no=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'last', 'next', 'noupd', 'V', 'open=B3/B3/B3:B3 B2 B1|next no=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'last', 'next', 'noupdset', 'V', 'open=B3/B3/B3:B3 B2 B1|next no=B3/B3/B3:|val=B3/T/B3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'last', 'next', 'act', 'V', 'open=B3/B3/B3:B3 B2 B1|next no=B3/B3/B3:|act=B3/B3/B3:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'last', 'next', 'clear', 'V', 'open=B3/B3/B3:B3 B2 B1|next no=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B3', 'last', 'next', 'delcur', 'V', 'open=B3/B3/B3:B3 B2 B1|next no=B3/B3/B3:|val=B2/B2/B2:B3 [B3 ]B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_last_next_expression()
    begin
        Cell('hand', 'B3', 'last', 'next', 'read', 'E', 'open=B3/eB3/eB3:B3 B2 B1|next no=B3/eB3/eB3:|ok=B3|res=');
        Cell('hand', 'B3', 'last', 'next', 'nochg', 'E', 'open=B3/eB3/eB3:B3 B2 B1|next no=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'last', 'next', 'noupd', 'E', 'open=B3/eB3/eB3:B3 B2 B1|next no=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'last', 'next', 'noupdset', 'E', 'open=B3/eB3/eB3:B3 B2 B1|next no=B3/eB3/eB3:|val=B3/eT/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'last', 'next', 'act', 'E', 'open=B3/eB3/eB3:B3 B2 B1|next no=B3/eB3/eB3:|act=B3/eB3/eB3:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'last', 'next', 'clear', 'E', 'open=B3/eB3/eB3:B3 B2 B1|next no=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B3', 'last', 'next', 'delcur', 'E', 'open=B3/eB3/eB3:B3 B2 B1|next no=B3/eB3/eB3:|val=B2/eB2/eB2:B3 [B3 ]B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_last_next_function()
    begin
        Cell('hand', 'B3', 'last', 'next', 'read', 'F', 'open=B3/fB3:B3 B2 B1|next no=B3/fB3:|ok=B3|res=');
        Cell('hand', 'B3', 'last', 'next', 'nochg', 'F', 'open=B3/fB3:B3 B2 B1|next no=B3/fB3:|val=B3/fB3:B3 [B3 ]B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'last', 'next', 'noupd', 'F', 'open=B3/fB3:B3 B2 B1|next no=B3/fB3:|val=B3/fB3:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'last', 'next', 'noupdset', 'F', 'open=B3/fB3:B3 B2 B1|next no=B3/fB3:|val=B3/fT:B3 [B3 ]B3|ok=|res=');
        Cell('hand', 'B3', 'last', 'next', 'act', 'F', 'open=B3/fB3:B3 B2 B1|next no=B3/fB3:|act=B3/fB3:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', 'last', 'next', 'clear', 'F', 'open=B3/fB3:B3 B2 B1|next no=B3/fB3:|val=B3/fB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('hand', 'B3', 'last', 'next', 'delcur', 'F', 'open=B3/fB3:B3 B2 B1|next no=B3/fB3:|val=B2/fB2:B3 [B3 ]B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_stay_variable()
    begin
        Cell('all', 'A1', '', '', 'read', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', '', '', 'nochg', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|val=A1/A1/A1:[A1 ]A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', '', '', 'noupd', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|val=A1/A1/A1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', '', '', 'noupdset', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|val=A1/T/A1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', '', '', 'act', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|act=A1/A1/A1:A1 S A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', '', '', 'delcur', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|val=A2/A2/A2:[A1 ]A1 A2 A3 B1 B2 B3 A2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_stay_expression()
    begin
        Cell('all', 'A1', '', '', 'read', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', '', '', 'nochg', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|val=A1/eA1/eA1:[A1 ]A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', '', '', 'noupd', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|val=A1/eA1/eA1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', '', '', 'noupdset', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|val=A1/eT/eA1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', '', '', 'act', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|act=A1/eA1/eA1:A1 S A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', '', '', 'delcur', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|val=A2/eA2/eA2:[A1 ]A1 A2 A3 B1 B2 B3 A2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_stay_function()
    begin
        Cell('all', 'A1', '', '', 'read', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', '', '', 'nochg', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|val=A1/fA1:[A1 ]A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', '', '', 'noupd', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|val=A1/fA1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', '', '', 'noupdset', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|val=A1/fT:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', '', '', 'act', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|act=A1/fA1:A1 S A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', '', '', 'delcur', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|val=A2/fA2:[A1 ]A1 A2 A3 B1 B2 B3 A2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_stay_prev_variable()
    begin
        Cell('all', 'A1', '', 'prev', 'read', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/A1/A1:|ok=|res=');
        Cell('all', 'A1', '', 'prev', 'nochg', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/A1/A1:|val=A1/A1/A1:[A1 ]A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', '', 'prev', 'noupd', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/A1/A1:|val=A1/A1/A1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', '', 'prev', 'noupdset', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/A1/A1:|val=A1/T/A1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', '', 'prev', 'act', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/A1/A1:|act=A1/A1/A1:A1 S A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', '', 'prev', 'delcur', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/A1/A1:|val=A2/A2/A2:[A1 ]A1 A2 A3 B1 B2 B3 A2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_stay_prev_expression()
    begin
        Cell('all', 'A1', '', 'prev', 'read', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/eA1/eA1:|ok=|res=');
        Cell('all', 'A1', '', 'prev', 'nochg', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/eA1/eA1:|val=A1/eA1/eA1:[A1 ]A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', '', 'prev', 'noupd', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/eA1/eA1:|val=A1/eA1/eA1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', '', 'prev', 'noupdset', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/eA1/eA1:|val=A1/eT/eA1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', '', 'prev', 'act', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/eA1/eA1:|act=A1/eA1/eA1:A1 S A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', '', 'prev', 'delcur', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/eA1/eA1:|val=A2/eA2/eA2:[A1 ]A1 A2 A3 B1 B2 B3 A2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_stay_prev_function()
    begin
        Cell('all', 'A1', '', 'prev', 'read', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/fA1:|ok=|res=');
        Cell('all', 'A1', '', 'prev', 'nochg', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/fA1:|val=A1/fA1:[A1 ]A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', '', 'prev', 'noupd', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/fA1:|val=A1/fA1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', '', 'prev', 'noupdset', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/fA1:|val=A1/fT:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', '', 'prev', 'act', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/fA1:|act=A1/fA1:A1 S A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', '', 'prev', 'delcur', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/fA1:|val=A2/fA2:[A1 ]A1 A2 A3 B1 B2 B3 A2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_stay_next_variable()
    begin
        Cell('all', 'A1', '', 'next', 'read', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|next=A2/A2/A2:|ok=A2|res=');
        Cell('all', 'A1', '', 'next', 'nochg', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|next=A2/A2/A2:|val=A2/A2/A2:A2 [A2 ]A2 A1 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A1', '', 'next', 'noupd', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|next=A2/A2/A2:|val=A2/A2/A2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A1', '', 'next', 'noupdset', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|next=A2/A2/A2:|val=A2/T/A2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A1', '', 'next', 'act', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|next=A2/A2/A2:|act=A2/A2/A2:A2 A2 S A2 A1 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A1', '', 'next', 'delcur', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|next=A2/A2/A2:|val=A1/A1/A1:A2 [A2 ]A2 A1 A1 A3 B1 B2 B3 A1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_stay_next_expression()
    begin
        Cell('all', 'A1', '', 'next', 'read', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|next=A2/eA2/eA2:|ok=A2|res=');
        Cell('all', 'A1', '', 'next', 'nochg', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|next=A2/eA2/eA2:|val=A2/eA2/eA2:A2 [A2 ]A2 A1 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A1', '', 'next', 'noupd', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|next=A2/eA2/eA2:|val=A2/eA2/eA2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A1', '', 'next', 'noupdset', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|next=A2/eA2/eA2:|val=A2/eT/eA2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A1', '', 'next', 'act', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|next=A2/eA2/eA2:|act=A2/eA2/eA2:A2 A2 S A2 A1 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A1', '', 'next', 'delcur', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|next=A2/eA2/eA2:|val=A1/eA1/eA1:A2 [A2 ]A2 A1 A1 A3 B1 B2 B3 A1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_stay_next_function()
    begin
        Cell('all', 'A1', '', 'next', 'read', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|next=A2/fA2:|ok=A2|res=');
        Cell('all', 'A1', '', 'next', 'nochg', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|next=A2/fA2:|val=A2/fA2:A2 [A2 ]A2 A1 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A1', '', 'next', 'noupd', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|next=A2/fA2:|val=A2/fA2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A1', '', 'next', 'noupdset', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|next=A2/fA2:|val=A2/fT:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A1', '', 'next', 'act', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|next=A2/fA2:|act=A2/fA2:A2 A2 S A2 A1 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A1', '', 'next', 'delcur', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|next=A2/fA2:|val=A1/fA1:A2 [A2 ]A2 A1 A1 A3 B1 B2 B3 A1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_first_variable()
    begin
        Cell('all', 'A1', 'first', '', 'read', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'first', '', 'nochg', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|val=A1/A1/A1:[A1 ]A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'first', '', 'noupd', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|val=A1/A1/A1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'first', '', 'noupdset', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|val=A1/T/A1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'first', '', 'act', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|act=A1/A1/A1:A1 S A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'first', '', 'delcur', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|val=A2/A2/A2:[A1 ]A1 A2 A3 B1 B2 B3 A2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_first_expression()
    begin
        Cell('all', 'A1', 'first', '', 'read', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'first', '', 'nochg', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|val=A1/eA1/eA1:[A1 ]A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'first', '', 'noupd', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|val=A1/eA1/eA1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'first', '', 'noupdset', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|val=A1/eT/eA1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'first', '', 'act', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|act=A1/eA1/eA1:A1 S A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'first', '', 'delcur', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|val=A2/eA2/eA2:[A1 ]A1 A2 A3 B1 B2 B3 A2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_first_function()
    begin
        Cell('all', 'A1', 'first', '', 'read', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'first', '', 'nochg', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|val=A1/fA1:[A1 ]A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'first', '', 'noupd', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|val=A1/fA1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'first', '', 'noupdset', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|val=A1/fT:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'first', '', 'act', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|act=A1/fA1:A1 S A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'first', '', 'delcur', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|val=A2/fA2:[A1 ]A1 A2 A3 B1 B2 B3 A2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_first_prev_variable()
    begin
        Cell('all', 'A1', 'first', 'prev', 'read', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/A1/A1:|ok=|res=');
        Cell('all', 'A1', 'first', 'prev', 'nochg', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/A1/A1:|val=A1/A1/A1:[A1 ]A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'first', 'prev', 'noupd', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/A1/A1:|val=A1/A1/A1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'first', 'prev', 'noupdset', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/A1/A1:|val=A1/T/A1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'first', 'prev', 'act', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/A1/A1:|act=A1/A1/A1:A1 S A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'first', 'prev', 'delcur', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/A1/A1:|val=A2/A2/A2:[A1 ]A1 A2 A3 B1 B2 B3 A2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_first_prev_expression()
    begin
        Cell('all', 'A1', 'first', 'prev', 'read', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/eA1/eA1:|ok=|res=');
        Cell('all', 'A1', 'first', 'prev', 'nochg', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/eA1/eA1:|val=A1/eA1/eA1:[A1 ]A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'first', 'prev', 'noupd', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/eA1/eA1:|val=A1/eA1/eA1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'first', 'prev', 'noupdset', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/eA1/eA1:|val=A1/eT/eA1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'first', 'prev', 'act', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/eA1/eA1:|act=A1/eA1/eA1:A1 S A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'first', 'prev', 'delcur', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/eA1/eA1:|val=A2/eA2/eA2:[A1 ]A1 A2 A3 B1 B2 B3 A2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_first_prev_function()
    begin
        Cell('all', 'A1', 'first', 'prev', 'read', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/fA1:|ok=|res=');
        Cell('all', 'A1', 'first', 'prev', 'nochg', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/fA1:|val=A1/fA1:[A1 ]A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'first', 'prev', 'noupd', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/fA1:|val=A1/fA1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'first', 'prev', 'noupdset', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/fA1:|val=A1/fT:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'first', 'prev', 'act', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/fA1:|act=A1/fA1:A1 S A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'first', 'prev', 'delcur', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|prev no=A1/fA1:|val=A2/fA2:[A1 ]A1 A2 A3 B1 B2 B3 A2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_first_next_variable()
    begin
        Cell('all', 'A1', 'first', 'next', 'read', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|next=A2/A2/A2:|ok=A2|res=');
        Cell('all', 'A1', 'first', 'next', 'nochg', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|next=A2/A2/A2:|val=A2/A2/A2:A2 [A2 ]A2 A1 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A1', 'first', 'next', 'noupd', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|next=A2/A2/A2:|val=A2/A2/A2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A1', 'first', 'next', 'noupdset', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|next=A2/A2/A2:|val=A2/T/A2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A1', 'first', 'next', 'act', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|next=A2/A2/A2:|act=A2/A2/A2:A2 A2 S A2 A1 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A1', 'first', 'next', 'delcur', 'V', 'open=A1/A1/A1:A1 A2 A3 B1 B2 B3 A1|next=A2/A2/A2:|val=A1/A1/A1:A2 [A2 ]A2 A1 A1 A3 B1 B2 B3 A1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_first_next_expression()
    begin
        Cell('all', 'A1', 'first', 'next', 'read', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|next=A2/eA2/eA2:|ok=A2|res=');
        Cell('all', 'A1', 'first', 'next', 'nochg', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|next=A2/eA2/eA2:|val=A2/eA2/eA2:A2 [A2 ]A2 A1 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A1', 'first', 'next', 'noupd', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|next=A2/eA2/eA2:|val=A2/eA2/eA2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A1', 'first', 'next', 'noupdset', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|next=A2/eA2/eA2:|val=A2/eT/eA2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A1', 'first', 'next', 'act', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|next=A2/eA2/eA2:|act=A2/eA2/eA2:A2 A2 S A2 A1 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A1', 'first', 'next', 'delcur', 'E', 'open=A1/eA1/eA1:A1 A2 A3 B1 B2 B3 A1|next=A2/eA2/eA2:|val=A1/eA1/eA1:A2 [A2 ]A2 A1 A1 A3 B1 B2 B3 A1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_first_next_function()
    begin
        Cell('all', 'A1', 'first', 'next', 'read', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|next=A2/fA2:|ok=A2|res=');
        Cell('all', 'A1', 'first', 'next', 'nochg', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|next=A2/fA2:|val=A2/fA2:A2 [A2 ]A2 A1 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A1', 'first', 'next', 'noupd', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|next=A2/fA2:|val=A2/fA2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A1', 'first', 'next', 'noupdset', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|next=A2/fA2:|val=A2/fT:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A1', 'first', 'next', 'act', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|next=A2/fA2:|act=A2/fA2:A2 A2 S A2 A1 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A1', 'first', 'next', 'delcur', 'F', 'open=A1/fA1:A1 A2 A3 B1 B2 B3 A1|next=A2/fA2:|val=A1/fA1:A2 [A2 ]A2 A1 A1 A3 B1 B2 B3 A1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_last_variable()
    begin
        Cell('all', 'A1', 'last', '', 'read', 'V', 'open=A1/A1/A1:A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'last', '', 'nochg', 'V', 'open=A1/A1/A1:A1 A1 A2 A3 B1 B2 B3 A1|val=A1/A1/A1:[A1 ]A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'last', '', 'noupd', 'V', 'open=A1/A1/A1:A1 A1 A2 A3 B1 B2 B3 A1|val=A1/A1/A1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'last', '', 'noupdset', 'V', 'open=A1/A1/A1:A1 A1 A2 A3 B1 B2 B3 A1|val=A1/T/A1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'last', '', 'act', 'V', 'open=A1/A1/A1:A1 A1 A2 A3 B1 B2 B3 A1|act=A1/A1/A1:A1 S A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'last', '', 'delcur', 'V', 'open=A1/A1/A1:A1 A1 A2 A3 B1 B2 B3 A1|val=A2/A2/A2:[A1 ]A1 A2 A3 B1 B2 B3 A2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_last_expression()
    begin
        Cell('all', 'A1', 'last', '', 'read', 'E', 'open=A1/eA1/eA1:A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'last', '', 'nochg', 'E', 'open=A1/eA1/eA1:A1 A1 A2 A3 B1 B2 B3 A1|val=A1/eA1/eA1:[A1 ]A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'last', '', 'noupd', 'E', 'open=A1/eA1/eA1:A1 A1 A2 A3 B1 B2 B3 A1|val=A1/eA1/eA1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'last', '', 'noupdset', 'E', 'open=A1/eA1/eA1:A1 A1 A2 A3 B1 B2 B3 A1|val=A1/eT/eA1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'last', '', 'act', 'E', 'open=A1/eA1/eA1:A1 A1 A2 A3 B1 B2 B3 A1|act=A1/eA1/eA1:A1 S A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'last', '', 'delcur', 'E', 'open=A1/eA1/eA1:A1 A1 A2 A3 B1 B2 B3 A1|val=A2/eA2/eA2:[A1 ]A1 A2 A3 B1 B2 B3 A2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_last_function()
    begin
        Cell('all', 'A1', 'last', '', 'read', 'F', 'open=A1/fA1:A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'last', '', 'nochg', 'F', 'open=A1/fA1:A1 A1 A2 A3 B1 B2 B3 A1|val=A1/fA1:[A1 ]A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'last', '', 'noupd', 'F', 'open=A1/fA1:A1 A1 A2 A3 B1 B2 B3 A1|val=A1/fA1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'last', '', 'noupdset', 'F', 'open=A1/fA1:A1 A1 A2 A3 B1 B2 B3 A1|val=A1/fT:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'last', '', 'act', 'F', 'open=A1/fA1:A1 A1 A2 A3 B1 B2 B3 A1|act=A1/fA1:A1 S A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'last', '', 'delcur', 'F', 'open=A1/fA1:A1 A1 A2 A3 B1 B2 B3 A1|val=A2/fA2:[A1 ]A1 A2 A3 B1 B2 B3 A2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_last_prev_variable()
    begin
        Cell('all', 'A1', 'last', 'prev', 'read', 'V', 'open=A1/A1/A1:A1 A1 A2 A3 B1 B2 B3 A1|prev no=A1/A1/A1:|ok=|res=');
        Cell('all', 'A1', 'last', 'prev', 'nochg', 'V', 'open=A1/A1/A1:A1 A1 A2 A3 B1 B2 B3 A1|prev no=A1/A1/A1:|val=A1/A1/A1:[A1 ]A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'last', 'prev', 'noupd', 'V', 'open=A1/A1/A1:A1 A1 A2 A3 B1 B2 B3 A1|prev no=A1/A1/A1:|val=A1/A1/A1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'last', 'prev', 'noupdset', 'V', 'open=A1/A1/A1:A1 A1 A2 A3 B1 B2 B3 A1|prev no=A1/A1/A1:|val=A1/T/A1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'last', 'prev', 'act', 'V', 'open=A1/A1/A1:A1 A1 A2 A3 B1 B2 B3 A1|prev no=A1/A1/A1:|act=A1/A1/A1:A1 S A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'last', 'prev', 'delcur', 'V', 'open=A1/A1/A1:A1 A1 A2 A3 B1 B2 B3 A1|prev no=A1/A1/A1:|val=A2/A2/A2:[A1 ]A1 A2 A3 B1 B2 B3 A2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_last_prev_expression()
    begin
        Cell('all', 'A1', 'last', 'prev', 'read', 'E', 'open=A1/eA1/eA1:A1 A1 A2 A3 B1 B2 B3 A1|prev no=A1/eA1/eA1:|ok=|res=');
        Cell('all', 'A1', 'last', 'prev', 'nochg', 'E', 'open=A1/eA1/eA1:A1 A1 A2 A3 B1 B2 B3 A1|prev no=A1/eA1/eA1:|val=A1/eA1/eA1:[A1 ]A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'last', 'prev', 'noupd', 'E', 'open=A1/eA1/eA1:A1 A1 A2 A3 B1 B2 B3 A1|prev no=A1/eA1/eA1:|val=A1/eA1/eA1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'last', 'prev', 'noupdset', 'E', 'open=A1/eA1/eA1:A1 A1 A2 A3 B1 B2 B3 A1|prev no=A1/eA1/eA1:|val=A1/eT/eA1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'last', 'prev', 'act', 'E', 'open=A1/eA1/eA1:A1 A1 A2 A3 B1 B2 B3 A1|prev no=A1/eA1/eA1:|act=A1/eA1/eA1:A1 S A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'last', 'prev', 'delcur', 'E', 'open=A1/eA1/eA1:A1 A1 A2 A3 B1 B2 B3 A1|prev no=A1/eA1/eA1:|val=A2/eA2/eA2:[A1 ]A1 A2 A3 B1 B2 B3 A2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_last_prev_function()
    begin
        Cell('all', 'A1', 'last', 'prev', 'read', 'F', 'open=A1/fA1:A1 A1 A2 A3 B1 B2 B3 A1|prev no=A1/fA1:|ok=|res=');
        Cell('all', 'A1', 'last', 'prev', 'nochg', 'F', 'open=A1/fA1:A1 A1 A2 A3 B1 B2 B3 A1|prev no=A1/fA1:|val=A1/fA1:[A1 ]A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'last', 'prev', 'noupd', 'F', 'open=A1/fA1:A1 A1 A2 A3 B1 B2 B3 A1|prev no=A1/fA1:|val=A1/fA1:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'last', 'prev', 'noupdset', 'F', 'open=A1/fA1:A1 A1 A2 A3 B1 B2 B3 A1|prev no=A1/fA1:|val=A1/fT:[A1 ]A1|ok=|res=');
        Cell('all', 'A1', 'last', 'prev', 'act', 'F', 'open=A1/fA1:A1 A1 A2 A3 B1 B2 B3 A1|prev no=A1/fA1:|act=A1/fA1:A1 S A1 A1 A2 A3 B1 B2 B3 A1|ok=|res=');
        Cell('all', 'A1', 'last', 'prev', 'delcur', 'F', 'open=A1/fA1:A1 A1 A2 A3 B1 B2 B3 A1|prev no=A1/fA1:|val=A2/fA2:[A1 ]A1 A2 A3 B1 B2 B3 A2|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_last_next_variable()
    begin
        Cell('all', 'A1', 'last', 'next', 'read', 'V', 'open=A1/A1/A1:A1 A1 A2 A3 B1 B2 B3 A1|next=A2/A2/A2:|ok=A2|res=');
        Cell('all', 'A1', 'last', 'next', 'nochg', 'V', 'open=A1/A1/A1:A1 A1 A2 A3 B1 B2 B3 A1|next=A2/A2/A2:|val=A2/A2/A2:A2 [A2 ]A2 A1 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A1', 'last', 'next', 'noupd', 'V', 'open=A1/A1/A1:A1 A1 A2 A3 B1 B2 B3 A1|next=A2/A2/A2:|val=A2/A2/A2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A1', 'last', 'next', 'noupdset', 'V', 'open=A1/A1/A1:A1 A1 A2 A3 B1 B2 B3 A1|next=A2/A2/A2:|val=A2/T/A2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A1', 'last', 'next', 'act', 'V', 'open=A1/A1/A1:A1 A1 A2 A3 B1 B2 B3 A1|next=A2/A2/A2:|act=A2/A2/A2:A2 A2 S A2 A1 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A1', 'last', 'next', 'delcur', 'V', 'open=A1/A1/A1:A1 A1 A2 A3 B1 B2 B3 A1|next=A2/A2/A2:|val=A1/A1/A1:A2 [A2 ]A2 A1 A1 A3 B1 B2 B3 A1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_last_next_expression()
    begin
        Cell('all', 'A1', 'last', 'next', 'read', 'E', 'open=A1/eA1/eA1:A1 A1 A2 A3 B1 B2 B3 A1|next=A2/eA2/eA2:|ok=A2|res=');
        Cell('all', 'A1', 'last', 'next', 'nochg', 'E', 'open=A1/eA1/eA1:A1 A1 A2 A3 B1 B2 B3 A1|next=A2/eA2/eA2:|val=A2/eA2/eA2:A2 [A2 ]A2 A1 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A1', 'last', 'next', 'noupd', 'E', 'open=A1/eA1/eA1:A1 A1 A2 A3 B1 B2 B3 A1|next=A2/eA2/eA2:|val=A2/eA2/eA2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A1', 'last', 'next', 'noupdset', 'E', 'open=A1/eA1/eA1:A1 A1 A2 A3 B1 B2 B3 A1|next=A2/eA2/eA2:|val=A2/eT/eA2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A1', 'last', 'next', 'act', 'E', 'open=A1/eA1/eA1:A1 A1 A2 A3 B1 B2 B3 A1|next=A2/eA2/eA2:|act=A2/eA2/eA2:A2 A2 S A2 A1 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A1', 'last', 'next', 'delcur', 'E', 'open=A1/eA1/eA1:A1 A1 A2 A3 B1 B2 B3 A1|next=A2/eA2/eA2:|val=A1/eA1/eA1:A2 [A2 ]A2 A1 A1 A3 B1 B2 B3 A1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A1_last_next_function()
    begin
        Cell('all', 'A1', 'last', 'next', 'read', 'F', 'open=A1/fA1:A1 A1 A2 A3 B1 B2 B3 A1|next=A2/fA2:|ok=A2|res=');
        Cell('all', 'A1', 'last', 'next', 'nochg', 'F', 'open=A1/fA1:A1 A1 A2 A3 B1 B2 B3 A1|next=A2/fA2:|val=A2/fA2:A2 [A2 ]A2 A1 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A1', 'last', 'next', 'noupd', 'F', 'open=A1/fA1:A1 A1 A2 A3 B1 B2 B3 A1|next=A2/fA2:|val=A2/fA2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A1', 'last', 'next', 'noupdset', 'F', 'open=A1/fA1:A1 A1 A2 A3 B1 B2 B3 A1|next=A2/fA2:|val=A2/fT:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A1', 'last', 'next', 'act', 'F', 'open=A1/fA1:A1 A1 A2 A3 B1 B2 B3 A1|next=A2/fA2:|act=A2/fA2:A2 A2 S A2 A1 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A1', 'last', 'next', 'delcur', 'F', 'open=A1/fA1:A1 A1 A2 A3 B1 B2 B3 A1|next=A2/fA2:|val=A1/fA1:A2 [A2 ]A2 A1 A1 A3 B1 B2 B3 A1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_stay_variable()
    begin
        Cell('all', 'A3', '', '', 'read', 'V', 'open=A3/A3/A3:A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', '', '', 'nochg', 'V', 'open=A3/A3/A3:A3 B1 B2 B3 A3 A2 A1|val=A3/A3/A3:A3 [A3 ]A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', '', '', 'noupd', 'V', 'open=A3/A3/A3:A3 B1 B2 B3 A3 A2 A1|val=A3/A3/A3:A3 [A3 ]A3|ok=|res=');
        Cell('all', 'A3', '', '', 'noupdset', 'V', 'open=A3/A3/A3:A3 B1 B2 B3 A3 A2 A1|val=A3/T/A3:A3 [A3 ]A3|ok=|res=');
        Cell('all', 'A3', '', '', 'act', 'V', 'open=A3/A3/A3:A3 B1 B2 B3 A3 A2 A1|act=A3/A3/A3:A3 A3 S A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', '', '', 'delcur', 'V', 'open=A3/A3/A3:A3 B1 B2 B3 A3 A2 A1|val=B1/B1/B1:A3 [A3 ]A3 B1 B2 B3 B1 A2 A1|ok=B1|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_stay_expression()
    begin
        Cell('all', 'A3', '', '', 'read', 'E', 'open=A3/eA3/eA3:A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', '', '', 'nochg', 'E', 'open=A3/eA3/eA3:A3 B1 B2 B3 A3 A2 A1|val=A3/eA3/eA3:A3 [A3 ]A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', '', '', 'noupd', 'E', 'open=A3/eA3/eA3:A3 B1 B2 B3 A3 A2 A1|val=A3/eA3/eA3:A3 [A3 ]A3|ok=|res=');
        Cell('all', 'A3', '', '', 'noupdset', 'E', 'open=A3/eA3/eA3:A3 B1 B2 B3 A3 A2 A1|val=A3/eT/eA3:A3 [A3 ]A3|ok=|res=');
        Cell('all', 'A3', '', '', 'act', 'E', 'open=A3/eA3/eA3:A3 B1 B2 B3 A3 A2 A1|act=A3/eA3/eA3:A3 A3 S A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', '', '', 'delcur', 'E', 'open=A3/eA3/eA3:A3 B1 B2 B3 A3 A2 A1|val=B1/eB1/eB1:A3 [A3 ]A3 B1 B2 B3 B1 A2 A1|ok=B1|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_stay_function()
    begin
        Cell('all', 'A3', '', '', 'read', 'F', 'open=A3/fA3:A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', '', '', 'nochg', 'F', 'open=A3/fA3:A3 B1 B2 B3 A3 A2 A1|val=A3/fA3:A3 [A3 ]A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', '', '', 'noupd', 'F', 'open=A3/fA3:A3 B1 B2 B3 A3 A2 A1|val=A3/fA3:A3 [A3 ]A3|ok=|res=');
        Cell('all', 'A3', '', '', 'noupdset', 'F', 'open=A3/fA3:A3 B1 B2 B3 A3 A2 A1|val=A3/fT:A3 [A3 ]A3|ok=|res=');
        Cell('all', 'A3', '', '', 'act', 'F', 'open=A3/fA3:A3 B1 B2 B3 A3 A2 A1|act=A3/fA3:A3 A3 S A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', '', '', 'delcur', 'F', 'open=A3/fA3:A3 B1 B2 B3 A3 A2 A1|val=B1/fB1:A3 [A3 ]A3 B1 B2 B3 B1 A2 A1|ok=B1|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_stay_prev_variable()
    begin
        Cell('all', 'A3', '', 'prev', 'read', 'V', 'open=A3/A3/A3:A3 B1 B2 B3 A3 A2 A1|prev=A2/A2/A2:|ok=A2|res=');
        Cell('all', 'A3', '', 'prev', 'nochg', 'V', 'open=A3/A3/A3:A3 B1 B2 B3 A3 A2 A1|prev=A2/A2/A2:|val=A2/A2/A2:A2 [A2 ]A2 A3 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A3', '', 'prev', 'noupd', 'V', 'open=A3/A3/A3:A3 B1 B2 B3 A3 A2 A1|prev=A2/A2/A2:|val=A2/A2/A2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A3', '', 'prev', 'noupdset', 'V', 'open=A3/A3/A3:A3 B1 B2 B3 A3 A2 A1|prev=A2/A2/A2:|val=A2/T/A2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A3', '', 'prev', 'act', 'V', 'open=A3/A3/A3:A3 B1 B2 B3 A3 A2 A1|prev=A2/A2/A2:|act=A2/A2/A2:A2 A2 S A2 A3 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A3', '', 'prev', 'delcur', 'V', 'open=A3/A3/A3:A3 B1 B2 B3 A3 A2 A1|prev=A2/A2/A2:|val=A3/A3/A3:A2 [A2 ]A2 A3 A3 B1 B2 B3 A3 A1|ok=A3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_stay_prev_expression()
    begin
        Cell('all', 'A3', '', 'prev', 'read', 'E', 'open=A3/eA3/eA3:A3 B1 B2 B3 A3 A2 A1|prev=A2/eA2/eA2:|ok=A2|res=');
        Cell('all', 'A3', '', 'prev', 'nochg', 'E', 'open=A3/eA3/eA3:A3 B1 B2 B3 A3 A2 A1|prev=A2/eA2/eA2:|val=A2/eA2/eA2:A2 [A2 ]A2 A3 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A3', '', 'prev', 'noupd', 'E', 'open=A3/eA3/eA3:A3 B1 B2 B3 A3 A2 A1|prev=A2/eA2/eA2:|val=A2/eA2/eA2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A3', '', 'prev', 'noupdset', 'E', 'open=A3/eA3/eA3:A3 B1 B2 B3 A3 A2 A1|prev=A2/eA2/eA2:|val=A2/eT/eA2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A3', '', 'prev', 'act', 'E', 'open=A3/eA3/eA3:A3 B1 B2 B3 A3 A2 A1|prev=A2/eA2/eA2:|act=A2/eA2/eA2:A2 A2 S A2 A3 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A3', '', 'prev', 'delcur', 'E', 'open=A3/eA3/eA3:A3 B1 B2 B3 A3 A2 A1|prev=A2/eA2/eA2:|val=A3/eA3/eA3:A2 [A2 ]A2 A3 A3 B1 B2 B3 A3 A1|ok=A3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_stay_prev_function()
    begin
        Cell('all', 'A3', '', 'prev', 'read', 'F', 'open=A3/fA3:A3 B1 B2 B3 A3 A2 A1|prev=A2/fA2:|ok=A2|res=');
        Cell('all', 'A3', '', 'prev', 'nochg', 'F', 'open=A3/fA3:A3 B1 B2 B3 A3 A2 A1|prev=A2/fA2:|val=A2/fA2:A2 [A2 ]A2 A3 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A3', '', 'prev', 'noupd', 'F', 'open=A3/fA3:A3 B1 B2 B3 A3 A2 A1|prev=A2/fA2:|val=A2/fA2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A3', '', 'prev', 'noupdset', 'F', 'open=A3/fA3:A3 B1 B2 B3 A3 A2 A1|prev=A2/fA2:|val=A2/fT:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A3', '', 'prev', 'act', 'F', 'open=A3/fA3:A3 B1 B2 B3 A3 A2 A1|prev=A2/fA2:|act=A2/fA2:A2 A2 S A2 A3 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A3', '', 'prev', 'delcur', 'F', 'open=A3/fA3:A3 B1 B2 B3 A3 A2 A1|prev=A2/fA2:|val=A3/fA3:A2 [A2 ]A2 A3 A3 B1 B2 B3 A3 A1|ok=A3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_stay_next_variable()
    begin
        Cell('all', 'A3', '', 'next', 'read', 'V', 'open=A3/A3/A3:A3 B1 B2 B3 A3 A2 A1|next=B1/B1/B1:|ok=B1|res=');
        Cell('all', 'A3', '', 'next', 'nochg', 'V', 'open=A3/A3/A3:A3 B1 B2 B3 A3 A2 A1|next=B1/B1/B1:|val=B1/B1/B1:B1 [B1 ]B1 A3 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('all', 'A3', '', 'next', 'noupd', 'V', 'open=A3/A3/A3:A3 B1 B2 B3 A3 A2 A1|next=B1/B1/B1:|val=B1/B1/B1:B1 [B1 ]B1|ok=|res=');
        Cell('all', 'A3', '', 'next', 'noupdset', 'V', 'open=A3/A3/A3:A3 B1 B2 B3 A3 A2 A1|next=B1/B1/B1:|val=B1/T/B1:B1 [B1 ]B1|ok=|res=');
        Cell('all', 'A3', '', 'next', 'act', 'V', 'open=A3/A3/A3:A3 B1 B2 B3 A3 A2 A1|next=B1/B1/B1:|act=B1/B1/B1:B1 B1 S B1 A3 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('all', 'A3', '', 'next', 'delcur', 'V', 'open=A3/A3/A3:A3 B1 B2 B3 A3 A2 A1|next=B1/B1/B1:|val=A3/A3/A3:B1 [B1 ]B1 A3 A3 B2 B3 A3 A2 A1|ok=A3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_stay_next_expression()
    begin
        Cell('all', 'A3', '', 'next', 'read', 'E', 'open=A3/eA3/eA3:A3 B1 B2 B3 A3 A2 A1|next=B1/eB1/eB1:|ok=B1|res=');
        Cell('all', 'A3', '', 'next', 'nochg', 'E', 'open=A3/eA3/eA3:A3 B1 B2 B3 A3 A2 A1|next=B1/eB1/eB1:|val=B1/eB1/eB1:B1 [B1 ]B1 A3 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('all', 'A3', '', 'next', 'noupd', 'E', 'open=A3/eA3/eA3:A3 B1 B2 B3 A3 A2 A1|next=B1/eB1/eB1:|val=B1/eB1/eB1:B1 [B1 ]B1|ok=|res=');
        Cell('all', 'A3', '', 'next', 'noupdset', 'E', 'open=A3/eA3/eA3:A3 B1 B2 B3 A3 A2 A1|next=B1/eB1/eB1:|val=B1/eT/eB1:B1 [B1 ]B1|ok=|res=');
        Cell('all', 'A3', '', 'next', 'act', 'E', 'open=A3/eA3/eA3:A3 B1 B2 B3 A3 A2 A1|next=B1/eB1/eB1:|act=B1/eB1/eB1:B1 B1 S B1 A3 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('all', 'A3', '', 'next', 'delcur', 'E', 'open=A3/eA3/eA3:A3 B1 B2 B3 A3 A2 A1|next=B1/eB1/eB1:|val=A3/eA3/eA3:B1 [B1 ]B1 A3 A3 B2 B3 A3 A2 A1|ok=A3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_stay_next_function()
    begin
        Cell('all', 'A3', '', 'next', 'read', 'F', 'open=A3/fA3:A3 B1 B2 B3 A3 A2 A1|next=B1/fB1:|ok=B1|res=');
        Cell('all', 'A3', '', 'next', 'nochg', 'F', 'open=A3/fA3:A3 B1 B2 B3 A3 A2 A1|next=B1/fB1:|val=B1/fB1:B1 [B1 ]B1 A3 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('all', 'A3', '', 'next', 'noupd', 'F', 'open=A3/fA3:A3 B1 B2 B3 A3 A2 A1|next=B1/fB1:|val=B1/fB1:B1 [B1 ]B1|ok=|res=');
        Cell('all', 'A3', '', 'next', 'noupdset', 'F', 'open=A3/fA3:A3 B1 B2 B3 A3 A2 A1|next=B1/fB1:|val=B1/fT:B1 [B1 ]B1|ok=|res=');
        Cell('all', 'A3', '', 'next', 'act', 'F', 'open=A3/fA3:A3 B1 B2 B3 A3 A2 A1|next=B1/fB1:|act=B1/fB1:B1 B1 S B1 A3 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('all', 'A3', '', 'next', 'delcur', 'F', 'open=A3/fA3:A3 B1 B2 B3 A3 A2 A1|next=B1/fB1:|val=A3/fA3:B1 [B1 ]B1 A3 A3 B2 B3 A3 A2 A1|ok=A3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_first_variable()
    begin
        Cell('all', 'A3', 'first', '', 'read', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', 'first', '', 'nochg', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|val=A3/A3/A3:A3 [A3 ]A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', 'first', '', 'noupd', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|val=A3/A3/A3:A3 [A3 ]A3|ok=|res=');
        Cell('all', 'A3', 'first', '', 'noupdset', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|val=A3/T/A3:A3 [A3 ]A3|ok=|res=');
        Cell('all', 'A3', 'first', '', 'act', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|act=A3/A3/A3:A3 A3 S A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', 'first', '', 'delcur', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|val=B1/B1/B1:A3 [A3 ]A3 B1 B2 B3 B1 A2 A1|ok=B1|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_first_expression()
    begin
        Cell('all', 'A3', 'first', '', 'read', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', 'first', '', 'nochg', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|val=A3/eA3/eA3:A3 [A3 ]A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', 'first', '', 'noupd', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|val=A3/eA3/eA3:A3 [A3 ]A3|ok=|res=');
        Cell('all', 'A3', 'first', '', 'noupdset', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|val=A3/eT/eA3:A3 [A3 ]A3|ok=|res=');
        Cell('all', 'A3', 'first', '', 'act', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|act=A3/eA3/eA3:A3 A3 S A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', 'first', '', 'delcur', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|val=B1/eB1/eB1:A3 [A3 ]A3 B1 B2 B3 B1 A2 A1|ok=B1|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_first_function()
    begin
        Cell('all', 'A3', 'first', '', 'read', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', 'first', '', 'nochg', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|val=A3/fA3:A3 [A3 ]A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', 'first', '', 'noupd', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|val=A3/fA3:A3 [A3 ]A3|ok=|res=');
        Cell('all', 'A3', 'first', '', 'noupdset', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|val=A3/fT:A3 [A3 ]A3|ok=|res=');
        Cell('all', 'A3', 'first', '', 'act', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|act=A3/fA3:A3 A3 S A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', 'first', '', 'delcur', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|val=B1/fB1:A3 [A3 ]A3 B1 B2 B3 B1 A2 A1|ok=B1|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_first_prev_variable()
    begin
        Cell('all', 'A3', 'first', 'prev', 'read', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/A2/A2:|ok=A2|res=');
        Cell('all', 'A3', 'first', 'prev', 'nochg', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/A2/A2:|val=A2/A2/A2:A2 [A2 ]A2 A3 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A3', 'first', 'prev', 'noupd', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/A2/A2:|val=A2/A2/A2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A3', 'first', 'prev', 'noupdset', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/A2/A2:|val=A2/T/A2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A3', 'first', 'prev', 'act', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/A2/A2:|act=A2/A2/A2:A2 A2 S A2 A3 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A3', 'first', 'prev', 'delcur', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/A2/A2:|val=A3/A3/A3:A2 [A2 ]A2 A3 A3 B1 B2 B3 A3 A1|ok=A3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_first_prev_expression()
    begin
        Cell('all', 'A3', 'first', 'prev', 'read', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/eA2/eA2:|ok=A2|res=');
        Cell('all', 'A3', 'first', 'prev', 'nochg', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/eA2/eA2:|val=A2/eA2/eA2:A2 [A2 ]A2 A3 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A3', 'first', 'prev', 'noupd', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/eA2/eA2:|val=A2/eA2/eA2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A3', 'first', 'prev', 'noupdset', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/eA2/eA2:|val=A2/eT/eA2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A3', 'first', 'prev', 'act', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/eA2/eA2:|act=A2/eA2/eA2:A2 A2 S A2 A3 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A3', 'first', 'prev', 'delcur', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/eA2/eA2:|val=A3/eA3/eA3:A2 [A2 ]A2 A3 A3 B1 B2 B3 A3 A1|ok=A3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_first_prev_function()
    begin
        Cell('all', 'A3', 'first', 'prev', 'read', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/fA2:|ok=A2|res=');
        Cell('all', 'A3', 'first', 'prev', 'nochg', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/fA2:|val=A2/fA2:A2 [A2 ]A2 A3 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A3', 'first', 'prev', 'noupd', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/fA2:|val=A2/fA2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A3', 'first', 'prev', 'noupdset', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/fA2:|val=A2/fT:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A3', 'first', 'prev', 'act', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/fA2:|act=A2/fA2:A2 A2 S A2 A3 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A3', 'first', 'prev', 'delcur', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/fA2:|val=A3/fA3:A2 [A2 ]A2 A3 A3 B1 B2 B3 A3 A1|ok=A3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_first_next_variable()
    begin
        Cell('all', 'A3', 'first', 'next', 'read', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/B1/B1:|ok=B1|res=');
        Cell('all', 'A3', 'first', 'next', 'nochg', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/B1/B1:|val=B1/B1/B1:B1 [B1 ]B1 A3 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('all', 'A3', 'first', 'next', 'noupd', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/B1/B1:|val=B1/B1/B1:B1 [B1 ]B1|ok=|res=');
        Cell('all', 'A3', 'first', 'next', 'noupdset', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/B1/B1:|val=B1/T/B1:B1 [B1 ]B1|ok=|res=');
        Cell('all', 'A3', 'first', 'next', 'act', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/B1/B1:|act=B1/B1/B1:B1 B1 S B1 A3 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('all', 'A3', 'first', 'next', 'delcur', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/B1/B1:|val=A3/A3/A3:B1 [B1 ]B1 A3 A3 B2 B3 A3 A2 A1|ok=A3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_first_next_expression()
    begin
        Cell('all', 'A3', 'first', 'next', 'read', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/eB1/eB1:|ok=B1|res=');
        Cell('all', 'A3', 'first', 'next', 'nochg', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/eB1/eB1:|val=B1/eB1/eB1:B1 [B1 ]B1 A3 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('all', 'A3', 'first', 'next', 'noupd', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/eB1/eB1:|val=B1/eB1/eB1:B1 [B1 ]B1|ok=|res=');
        Cell('all', 'A3', 'first', 'next', 'noupdset', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/eB1/eB1:|val=B1/eT/eB1:B1 [B1 ]B1|ok=|res=');
        Cell('all', 'A3', 'first', 'next', 'act', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/eB1/eB1:|act=B1/eB1/eB1:B1 B1 S B1 A3 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('all', 'A3', 'first', 'next', 'delcur', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/eB1/eB1:|val=A3/eA3/eA3:B1 [B1 ]B1 A3 A3 B2 B3 A3 A2 A1|ok=A3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_first_next_function()
    begin
        Cell('all', 'A3', 'first', 'next', 'read', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/fB1:|ok=B1|res=');
        Cell('all', 'A3', 'first', 'next', 'nochg', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/fB1:|val=B1/fB1:B1 [B1 ]B1 A3 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('all', 'A3', 'first', 'next', 'noupd', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/fB1:|val=B1/fB1:B1 [B1 ]B1|ok=|res=');
        Cell('all', 'A3', 'first', 'next', 'noupdset', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/fB1:|val=B1/fT:B1 [B1 ]B1|ok=|res=');
        Cell('all', 'A3', 'first', 'next', 'act', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/fB1:|act=B1/fB1:B1 B1 S B1 A3 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('all', 'A3', 'first', 'next', 'delcur', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/fB1:|val=A3/fA3:B1 [B1 ]B1 A3 A3 B2 B3 A3 A2 A1|ok=A3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_last_variable()
    begin
        Cell('all', 'A3', 'last', '', 'read', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', 'last', '', 'nochg', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|val=A3/A3/A3:A3 [A3 ]A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', 'last', '', 'noupd', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|val=A3/A3/A3:A3 [A3 ]A3|ok=|res=');
        Cell('all', 'A3', 'last', '', 'noupdset', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|val=A3/T/A3:A3 [A3 ]A3|ok=|res=');
        Cell('all', 'A3', 'last', '', 'act', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|act=A3/A3/A3:A3 A3 S A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', 'last', '', 'delcur', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|val=B1/B1/B1:A3 [A3 ]A3 B1 B2 B3 B1 A2 A1|ok=B1|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_last_expression()
    begin
        Cell('all', 'A3', 'last', '', 'read', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', 'last', '', 'nochg', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|val=A3/eA3/eA3:A3 [A3 ]A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', 'last', '', 'noupd', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|val=A3/eA3/eA3:A3 [A3 ]A3|ok=|res=');
        Cell('all', 'A3', 'last', '', 'noupdset', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|val=A3/eT/eA3:A3 [A3 ]A3|ok=|res=');
        Cell('all', 'A3', 'last', '', 'act', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|act=A3/eA3/eA3:A3 A3 S A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', 'last', '', 'delcur', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|val=B1/eB1/eB1:A3 [A3 ]A3 B1 B2 B3 B1 A2 A1|ok=B1|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_last_function()
    begin
        Cell('all', 'A3', 'last', '', 'read', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', 'last', '', 'nochg', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|val=A3/fA3:A3 [A3 ]A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', 'last', '', 'noupd', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|val=A3/fA3:A3 [A3 ]A3|ok=|res=');
        Cell('all', 'A3', 'last', '', 'noupdset', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|val=A3/fT:A3 [A3 ]A3|ok=|res=');
        Cell('all', 'A3', 'last', '', 'act', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|act=A3/fA3:A3 A3 S A3 A3 B1 B2 B3 A3 A2 A1|ok=A3|res=');
        Cell('all', 'A3', 'last', '', 'delcur', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|val=B1/fB1:A3 [A3 ]A3 B1 B2 B3 B1 A2 A1|ok=B1|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_last_prev_variable()
    begin
        Cell('all', 'A3', 'last', 'prev', 'read', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/A2/A2:|ok=A2|res=');
        Cell('all', 'A3', 'last', 'prev', 'nochg', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/A2/A2:|val=A2/A2/A2:A2 [A2 ]A2 A3 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A3', 'last', 'prev', 'noupd', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/A2/A2:|val=A2/A2/A2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A3', 'last', 'prev', 'noupdset', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/A2/A2:|val=A2/T/A2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A3', 'last', 'prev', 'act', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/A2/A2:|act=A2/A2/A2:A2 A2 S A2 A3 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A3', 'last', 'prev', 'delcur', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/A2/A2:|val=A3/A3/A3:A2 [A2 ]A2 A3 A3 B1 B2 B3 A3 A1|ok=A3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_last_prev_expression()
    begin
        Cell('all', 'A3', 'last', 'prev', 'read', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/eA2/eA2:|ok=A2|res=');
        Cell('all', 'A3', 'last', 'prev', 'nochg', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/eA2/eA2:|val=A2/eA2/eA2:A2 [A2 ]A2 A3 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A3', 'last', 'prev', 'noupd', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/eA2/eA2:|val=A2/eA2/eA2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A3', 'last', 'prev', 'noupdset', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/eA2/eA2:|val=A2/eT/eA2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A3', 'last', 'prev', 'act', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/eA2/eA2:|act=A2/eA2/eA2:A2 A2 S A2 A3 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A3', 'last', 'prev', 'delcur', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/eA2/eA2:|val=A3/eA3/eA3:A2 [A2 ]A2 A3 A3 B1 B2 B3 A3 A1|ok=A3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_last_prev_function()
    begin
        Cell('all', 'A3', 'last', 'prev', 'read', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/fA2:|ok=A2|res=');
        Cell('all', 'A3', 'last', 'prev', 'nochg', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/fA2:|val=A2/fA2:A2 [A2 ]A2 A3 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A3', 'last', 'prev', 'noupd', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/fA2:|val=A2/fA2:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A3', 'last', 'prev', 'noupdset', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/fA2:|val=A2/fT:A2 [A2 ]A2|ok=|res=');
        Cell('all', 'A3', 'last', 'prev', 'act', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/fA2:|act=A2/fA2:A2 A2 S A2 A3 A2 A2 A3 B1 B2 B3 A2 A1|ok=A2|res=');
        Cell('all', 'A3', 'last', 'prev', 'delcur', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|prev=A2/fA2:|val=A3/fA3:A2 [A2 ]A2 A3 A3 B1 B2 B3 A3 A1|ok=A3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_last_next_variable()
    begin
        Cell('all', 'A3', 'last', 'next', 'read', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/B1/B1:|ok=B1|res=');
        Cell('all', 'A3', 'last', 'next', 'nochg', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/B1/B1:|val=B1/B1/B1:B1 [B1 ]B1 A3 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('all', 'A3', 'last', 'next', 'noupd', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/B1/B1:|val=B1/B1/B1:B1 [B1 ]B1|ok=|res=');
        Cell('all', 'A3', 'last', 'next', 'noupdset', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/B1/B1:|val=B1/T/B1:B1 [B1 ]B1|ok=|res=');
        Cell('all', 'A3', 'last', 'next', 'act', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/B1/B1:|act=B1/B1/B1:B1 B1 S B1 A3 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('all', 'A3', 'last', 'next', 'delcur', 'V', 'open=A3/A3/A3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/B1/B1:|val=A3/A3/A3:B1 [B1 ]B1 A3 A3 B2 B3 A3 A2 A1|ok=A3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_last_next_expression()
    begin
        Cell('all', 'A3', 'last', 'next', 'read', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/eB1/eB1:|ok=B1|res=');
        Cell('all', 'A3', 'last', 'next', 'nochg', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/eB1/eB1:|val=B1/eB1/eB1:B1 [B1 ]B1 A3 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('all', 'A3', 'last', 'next', 'noupd', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/eB1/eB1:|val=B1/eB1/eB1:B1 [B1 ]B1|ok=|res=');
        Cell('all', 'A3', 'last', 'next', 'noupdset', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/eB1/eB1:|val=B1/eT/eB1:B1 [B1 ]B1|ok=|res=');
        Cell('all', 'A3', 'last', 'next', 'act', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/eB1/eB1:|act=B1/eB1/eB1:B1 B1 S B1 A3 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('all', 'A3', 'last', 'next', 'delcur', 'E', 'open=A3/eA3/eA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/eB1/eB1:|val=A3/eA3/eA3:B1 [B1 ]B1 A3 A3 B2 B3 A3 A2 A1|ok=A3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_A3_last_next_function()
    begin
        Cell('all', 'A3', 'last', 'next', 'read', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/fB1:|ok=B1|res=');
        Cell('all', 'A3', 'last', 'next', 'nochg', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/fB1:|val=B1/fB1:B1 [B1 ]B1 A3 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('all', 'A3', 'last', 'next', 'noupd', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/fB1:|val=B1/fB1:B1 [B1 ]B1|ok=|res=');
        Cell('all', 'A3', 'last', 'next', 'noupdset', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/fB1:|val=B1/fT:B1 [B1 ]B1|ok=|res=');
        Cell('all', 'A3', 'last', 'next', 'act', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/fB1:|act=B1/fB1:B1 B1 S B1 A3 B1 B1 B2 B3 B1 A3 A2 A1|ok=B1|res=');
        Cell('all', 'A3', 'last', 'next', 'delcur', 'F', 'open=A3/fA3:A3 A3 B1 B2 B3 A3 A2 A1|next=B1/fB1:|val=A3/fA3:B1 [B1 ]B1 A3 A3 B2 B3 A3 A2 A1|ok=A3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_stay_variable()
    begin
        Cell('all', 'B3', '', '', 'read', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', '', '', 'nochg', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|val=B3/B3/B3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', '', '', 'noupd', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|val=B3/B3/B3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', '', '', 'noupdset', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|val=B3/T/B3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', '', '', 'act', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|act=B3/B3/B3:B3 B3 S B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', '', '', 'delcur', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|val=B2/B2/B2:B3 [B3 ]B3 B2 B1 A3 A2 A1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_stay_expression()
    begin
        Cell('all', 'B3', '', '', 'read', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', '', '', 'nochg', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|val=B3/eB3/eB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', '', '', 'noupd', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|val=B3/eB3/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', '', '', 'noupdset', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|val=B3/eT/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', '', '', 'act', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|act=B3/eB3/eB3:B3 B3 S B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', '', '', 'delcur', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|val=B2/eB2/eB2:B3 [B3 ]B3 B2 B1 A3 A2 A1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_stay_function()
    begin
        Cell('all', 'B3', '', '', 'read', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', '', '', 'nochg', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|val=B3/fB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', '', '', 'noupd', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|val=B3/fB3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', '', '', 'noupdset', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|val=B3/fT:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', '', '', 'act', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|act=B3/fB3:B3 B3 S B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', '', '', 'delcur', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|val=B2/fB2:B3 [B3 ]B3 B2 B1 A3 A2 A1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_stay_prev_variable()
    begin
        Cell('all', 'B3', '', 'prev', 'read', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|prev=B2/B2/B2:|ok=B2|res=');
        Cell('all', 'B3', '', 'prev', 'nochg', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|prev=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('all', 'B3', '', 'prev', 'noupd', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|prev=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2|ok=|res=');
        Cell('all', 'B3', '', 'prev', 'noupdset', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|prev=B2/B2/B2:|val=B2/T/B2:B2 [B2 ]B2|ok=|res=');
        Cell('all', 'B3', '', 'prev', 'act', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|prev=B2/B2/B2:|act=B2/B2/B2:B2 B2 S B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('all', 'B3', '', 'prev', 'delcur', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|prev=B2/B2/B2:|val=B3/B3/B3:B2 [B2 ]B2 B3 B3 B1 A3 A2 A1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_stay_prev_expression()
    begin
        Cell('all', 'B3', '', 'prev', 'read', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|prev=B2/eB2/eB2:|ok=B2|res=');
        Cell('all', 'B3', '', 'prev', 'nochg', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|prev=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('all', 'B3', '', 'prev', 'noupd', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|prev=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('all', 'B3', '', 'prev', 'noupdset', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|prev=B2/eB2/eB2:|val=B2/eT/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('all', 'B3', '', 'prev', 'act', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|prev=B2/eB2/eB2:|act=B2/eB2/eB2:B2 B2 S B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('all', 'B3', '', 'prev', 'delcur', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|prev=B2/eB2/eB2:|val=B3/eB3/eB3:B2 [B2 ]B2 B3 B3 B1 A3 A2 A1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_stay_prev_function()
    begin
        Cell('all', 'B3', '', 'prev', 'read', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|prev=B2/fB2:|ok=B2|res=');
        Cell('all', 'B3', '', 'prev', 'nochg', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|prev=B2/fB2:|val=B2/fB2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('all', 'B3', '', 'prev', 'noupd', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|prev=B2/fB2:|val=B2/fB2:B2 [B2 ]B2|ok=|res=');
        Cell('all', 'B3', '', 'prev', 'noupdset', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|prev=B2/fB2:|val=B2/fT:B2 [B2 ]B2|ok=|res=');
        Cell('all', 'B3', '', 'prev', 'act', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|prev=B2/fB2:|act=B2/fB2:B2 B2 S B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('all', 'B3', '', 'prev', 'delcur', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|prev=B2/fB2:|val=B3/fB3:B2 [B2 ]B2 B3 B3 B1 A3 A2 A1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_stay_next_variable()
    begin
        Cell('all', 'B3', '', 'next', 'read', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|next no=B3/B3/B3:|ok=B3|res=');
        Cell('all', 'B3', '', 'next', 'nochg', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|next no=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', '', 'next', 'noupd', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|next no=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', '', 'next', 'noupdset', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|next no=B3/B3/B3:|val=B3/T/B3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', '', 'next', 'act', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|next no=B3/B3/B3:|act=B3/B3/B3:B3 B3 S B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', '', 'next', 'delcur', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|next no=B3/B3/B3:|val=B2/B2/B2:B3 [B3 ]B3 B2 B1 A3 A2 A1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_stay_next_expression()
    begin
        Cell('all', 'B3', '', 'next', 'read', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|next no=B3/eB3/eB3:|ok=B3|res=');
        Cell('all', 'B3', '', 'next', 'nochg', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|next no=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', '', 'next', 'noupd', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|next no=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', '', 'next', 'noupdset', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|next no=B3/eB3/eB3:|val=B3/eT/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', '', 'next', 'act', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|next no=B3/eB3/eB3:|act=B3/eB3/eB3:B3 B3 S B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', '', 'next', 'delcur', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|next no=B3/eB3/eB3:|val=B2/eB2/eB2:B3 [B3 ]B3 B2 B1 A3 A2 A1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_stay_next_function()
    begin
        Cell('all', 'B3', '', 'next', 'read', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|next no=B3/fB3:|ok=B3|res=');
        Cell('all', 'B3', '', 'next', 'nochg', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|next no=B3/fB3:|val=B3/fB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', '', 'next', 'noupd', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|next no=B3/fB3:|val=B3/fB3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', '', 'next', 'noupdset', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|next no=B3/fB3:|val=B3/fT:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', '', 'next', 'act', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|next no=B3/fB3:|act=B3/fB3:B3 B3 S B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', '', 'next', 'delcur', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|next no=B3/fB3:|val=B2/fB2:B3 [B3 ]B3 B2 B1 A3 A2 A1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_first_variable()
    begin
        Cell('all', 'B3', 'first', '', 'read', 'V', 'open=B3/B3/B3:B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'first', '', 'nochg', 'V', 'open=B3/B3/B3:B3 B3 B2 B1 A3 A2 A1|val=B3/B3/B3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'first', '', 'noupd', 'V', 'open=B3/B3/B3:B3 B3 B2 B1 A3 A2 A1|val=B3/B3/B3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'first', '', 'noupdset', 'V', 'open=B3/B3/B3:B3 B3 B2 B1 A3 A2 A1|val=B3/T/B3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'first', '', 'act', 'V', 'open=B3/B3/B3:B3 B3 B2 B1 A3 A2 A1|act=B3/B3/B3:B3 B3 S B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'first', '', 'delcur', 'V', 'open=B3/B3/B3:B3 B3 B2 B1 A3 A2 A1|val=B2/B2/B2:B3 [B3 ]B3 B2 B1 A3 A2 A1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_first_expression()
    begin
        Cell('all', 'B3', 'first', '', 'read', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'first', '', 'nochg', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1 A3 A2 A1|val=B3/eB3/eB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'first', '', 'noupd', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1 A3 A2 A1|val=B3/eB3/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'first', '', 'noupdset', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1 A3 A2 A1|val=B3/eT/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'first', '', 'act', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1 A3 A2 A1|act=B3/eB3/eB3:B3 B3 S B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'first', '', 'delcur', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1 A3 A2 A1|val=B2/eB2/eB2:B3 [B3 ]B3 B2 B1 A3 A2 A1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_first_function()
    begin
        Cell('all', 'B3', 'first', '', 'read', 'F', 'open=B3/fB3:B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'first', '', 'nochg', 'F', 'open=B3/fB3:B3 B3 B2 B1 A3 A2 A1|val=B3/fB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'first', '', 'noupd', 'F', 'open=B3/fB3:B3 B3 B2 B1 A3 A2 A1|val=B3/fB3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'first', '', 'noupdset', 'F', 'open=B3/fB3:B3 B3 B2 B1 A3 A2 A1|val=B3/fT:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'first', '', 'act', 'F', 'open=B3/fB3:B3 B3 B2 B1 A3 A2 A1|act=B3/fB3:B3 B3 S B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'first', '', 'delcur', 'F', 'open=B3/fB3:B3 B3 B2 B1 A3 A2 A1|val=B2/fB2:B3 [B3 ]B3 B2 B1 A3 A2 A1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_first_prev_variable()
    begin
        Cell('all', 'B3', 'first', 'prev', 'read', 'V', 'open=B3/B3/B3:B3 B3 B2 B1 A3 A2 A1|prev=B2/B2/B2:|ok=B2|res=');
        Cell('all', 'B3', 'first', 'prev', 'nochg', 'V', 'open=B3/B3/B3:B3 B3 B2 B1 A3 A2 A1|prev=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('all', 'B3', 'first', 'prev', 'noupd', 'V', 'open=B3/B3/B3:B3 B3 B2 B1 A3 A2 A1|prev=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2|ok=|res=');
        Cell('all', 'B3', 'first', 'prev', 'noupdset', 'V', 'open=B3/B3/B3:B3 B3 B2 B1 A3 A2 A1|prev=B2/B2/B2:|val=B2/T/B2:B2 [B2 ]B2|ok=|res=');
        Cell('all', 'B3', 'first', 'prev', 'act', 'V', 'open=B3/B3/B3:B3 B3 B2 B1 A3 A2 A1|prev=B2/B2/B2:|act=B2/B2/B2:B2 B2 S B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('all', 'B3', 'first', 'prev', 'delcur', 'V', 'open=B3/B3/B3:B3 B3 B2 B1 A3 A2 A1|prev=B2/B2/B2:|val=B3/B3/B3:B2 [B2 ]B2 B3 B3 B1 A3 A2 A1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_first_prev_expression()
    begin
        Cell('all', 'B3', 'first', 'prev', 'read', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1 A3 A2 A1|prev=B2/eB2/eB2:|ok=B2|res=');
        Cell('all', 'B3', 'first', 'prev', 'nochg', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1 A3 A2 A1|prev=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('all', 'B3', 'first', 'prev', 'noupd', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1 A3 A2 A1|prev=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('all', 'B3', 'first', 'prev', 'noupdset', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1 A3 A2 A1|prev=B2/eB2/eB2:|val=B2/eT/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('all', 'B3', 'first', 'prev', 'act', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1 A3 A2 A1|prev=B2/eB2/eB2:|act=B2/eB2/eB2:B2 B2 S B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('all', 'B3', 'first', 'prev', 'delcur', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1 A3 A2 A1|prev=B2/eB2/eB2:|val=B3/eB3/eB3:B2 [B2 ]B2 B3 B3 B1 A3 A2 A1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_first_prev_function()
    begin
        Cell('all', 'B3', 'first', 'prev', 'read', 'F', 'open=B3/fB3:B3 B3 B2 B1 A3 A2 A1|prev=B2/fB2:|ok=B2|res=');
        Cell('all', 'B3', 'first', 'prev', 'nochg', 'F', 'open=B3/fB3:B3 B3 B2 B1 A3 A2 A1|prev=B2/fB2:|val=B2/fB2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('all', 'B3', 'first', 'prev', 'noupd', 'F', 'open=B3/fB3:B3 B3 B2 B1 A3 A2 A1|prev=B2/fB2:|val=B2/fB2:B2 [B2 ]B2|ok=|res=');
        Cell('all', 'B3', 'first', 'prev', 'noupdset', 'F', 'open=B3/fB3:B3 B3 B2 B1 A3 A2 A1|prev=B2/fB2:|val=B2/fT:B2 [B2 ]B2|ok=|res=');
        Cell('all', 'B3', 'first', 'prev', 'act', 'F', 'open=B3/fB3:B3 B3 B2 B1 A3 A2 A1|prev=B2/fB2:|act=B2/fB2:B2 B2 S B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('all', 'B3', 'first', 'prev', 'delcur', 'F', 'open=B3/fB3:B3 B3 B2 B1 A3 A2 A1|prev=B2/fB2:|val=B3/fB3:B2 [B2 ]B2 B3 B3 B1 A3 A2 A1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_first_next_variable()
    begin
        Cell('all', 'B3', 'first', 'next', 'read', 'V', 'open=B3/B3/B3:B3 B3 B2 B1 A3 A2 A1|next no=B3/B3/B3:|ok=B3|res=');
        Cell('all', 'B3', 'first', 'next', 'nochg', 'V', 'open=B3/B3/B3:B3 B3 B2 B1 A3 A2 A1|next no=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'first', 'next', 'noupd', 'V', 'open=B3/B3/B3:B3 B3 B2 B1 A3 A2 A1|next no=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'first', 'next', 'noupdset', 'V', 'open=B3/B3/B3:B3 B3 B2 B1 A3 A2 A1|next no=B3/B3/B3:|val=B3/T/B3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'first', 'next', 'act', 'V', 'open=B3/B3/B3:B3 B3 B2 B1 A3 A2 A1|next no=B3/B3/B3:|act=B3/B3/B3:B3 B3 S B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'first', 'next', 'delcur', 'V', 'open=B3/B3/B3:B3 B3 B2 B1 A3 A2 A1|next no=B3/B3/B3:|val=B2/B2/B2:B3 [B3 ]B3 B2 B1 A3 A2 A1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_first_next_expression()
    begin
        Cell('all', 'B3', 'first', 'next', 'read', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1 A3 A2 A1|next no=B3/eB3/eB3:|ok=B3|res=');
        Cell('all', 'B3', 'first', 'next', 'nochg', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1 A3 A2 A1|next no=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'first', 'next', 'noupd', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1 A3 A2 A1|next no=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'first', 'next', 'noupdset', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1 A3 A2 A1|next no=B3/eB3/eB3:|val=B3/eT/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'first', 'next', 'act', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1 A3 A2 A1|next no=B3/eB3/eB3:|act=B3/eB3/eB3:B3 B3 S B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'first', 'next', 'delcur', 'E', 'open=B3/eB3/eB3:B3 B3 B2 B1 A3 A2 A1|next no=B3/eB3/eB3:|val=B2/eB2/eB2:B3 [B3 ]B3 B2 B1 A3 A2 A1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_first_next_function()
    begin
        Cell('all', 'B3', 'first', 'next', 'read', 'F', 'open=B3/fB3:B3 B3 B2 B1 A3 A2 A1|next no=B3/fB3:|ok=B3|res=');
        Cell('all', 'B3', 'first', 'next', 'nochg', 'F', 'open=B3/fB3:B3 B3 B2 B1 A3 A2 A1|next no=B3/fB3:|val=B3/fB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'first', 'next', 'noupd', 'F', 'open=B3/fB3:B3 B3 B2 B1 A3 A2 A1|next no=B3/fB3:|val=B3/fB3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'first', 'next', 'noupdset', 'F', 'open=B3/fB3:B3 B3 B2 B1 A3 A2 A1|next no=B3/fB3:|val=B3/fT:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'first', 'next', 'act', 'F', 'open=B3/fB3:B3 B3 B2 B1 A3 A2 A1|next no=B3/fB3:|act=B3/fB3:B3 B3 S B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'first', 'next', 'delcur', 'F', 'open=B3/fB3:B3 B3 B2 B1 A3 A2 A1|next no=B3/fB3:|val=B2/fB2:B3 [B3 ]B3 B2 B1 A3 A2 A1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_last_variable()
    begin
        Cell('all', 'B3', 'last', '', 'read', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'last', '', 'nochg', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|val=B3/B3/B3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'last', '', 'noupd', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|val=B3/B3/B3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'last', '', 'noupdset', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|val=B3/T/B3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'last', '', 'act', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|act=B3/B3/B3:B3 B3 S B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'last', '', 'delcur', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|val=B2/B2/B2:B3 [B3 ]B3 B2 B1 A3 A2 A1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_last_expression()
    begin
        Cell('all', 'B3', 'last', '', 'read', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'last', '', 'nochg', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|val=B3/eB3/eB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'last', '', 'noupd', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|val=B3/eB3/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'last', '', 'noupdset', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|val=B3/eT/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'last', '', 'act', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|act=B3/eB3/eB3:B3 B3 S B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'last', '', 'delcur', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|val=B2/eB2/eB2:B3 [B3 ]B3 B2 B1 A3 A2 A1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_last_function()
    begin
        Cell('all', 'B3', 'last', '', 'read', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'last', '', 'nochg', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|val=B3/fB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'last', '', 'noupd', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|val=B3/fB3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'last', '', 'noupdset', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|val=B3/fT:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'last', '', 'act', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|act=B3/fB3:B3 B3 S B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'last', '', 'delcur', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|val=B2/fB2:B3 [B3 ]B3 B2 B1 A3 A2 A1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_last_prev_variable()
    begin
        Cell('all', 'B3', 'last', 'prev', 'read', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|prev=B2/B2/B2:|ok=B2|res=');
        Cell('all', 'B3', 'last', 'prev', 'nochg', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|prev=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('all', 'B3', 'last', 'prev', 'noupd', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|prev=B2/B2/B2:|val=B2/B2/B2:B2 [B2 ]B2|ok=|res=');
        Cell('all', 'B3', 'last', 'prev', 'noupdset', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|prev=B2/B2/B2:|val=B2/T/B2:B2 [B2 ]B2|ok=|res=');
        Cell('all', 'B3', 'last', 'prev', 'act', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|prev=B2/B2/B2:|act=B2/B2/B2:B2 B2 S B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('all', 'B3', 'last', 'prev', 'delcur', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|prev=B2/B2/B2:|val=B3/B3/B3:B2 [B2 ]B2 B3 B3 B1 A3 A2 A1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_last_prev_expression()
    begin
        Cell('all', 'B3', 'last', 'prev', 'read', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|prev=B2/eB2/eB2:|ok=B2|res=');
        Cell('all', 'B3', 'last', 'prev', 'nochg', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|prev=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('all', 'B3', 'last', 'prev', 'noupd', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|prev=B2/eB2/eB2:|val=B2/eB2/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('all', 'B3', 'last', 'prev', 'noupdset', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|prev=B2/eB2/eB2:|val=B2/eT/eB2:B2 [B2 ]B2|ok=|res=');
        Cell('all', 'B3', 'last', 'prev', 'act', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|prev=B2/eB2/eB2:|act=B2/eB2/eB2:B2 B2 S B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('all', 'B3', 'last', 'prev', 'delcur', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|prev=B2/eB2/eB2:|val=B3/eB3/eB3:B2 [B2 ]B2 B3 B3 B1 A3 A2 A1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_last_prev_function()
    begin
        Cell('all', 'B3', 'last', 'prev', 'read', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|prev=B2/fB2:|ok=B2|res=');
        Cell('all', 'B3', 'last', 'prev', 'nochg', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|prev=B2/fB2:|val=B2/fB2:B2 [B2 ]B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('all', 'B3', 'last', 'prev', 'noupd', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|prev=B2/fB2:|val=B2/fB2:B2 [B2 ]B2|ok=|res=');
        Cell('all', 'B3', 'last', 'prev', 'noupdset', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|prev=B2/fB2:|val=B2/fT:B2 [B2 ]B2|ok=|res=');
        Cell('all', 'B3', 'last', 'prev', 'act', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|prev=B2/fB2:|act=B2/fB2:B2 B2 S B2 B3 B2 B2 B3 B2 B1 A3 A2 A1|ok=B2|res=');
        Cell('all', 'B3', 'last', 'prev', 'delcur', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|prev=B2/fB2:|val=B3/fB3:B2 [B2 ]B2 B3 B3 B1 A3 A2 A1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_last_next_variable()
    begin
        Cell('all', 'B3', 'last', 'next', 'read', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|next no=B3/B3/B3:|ok=B3|res=');
        Cell('all', 'B3', 'last', 'next', 'nochg', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|next no=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'last', 'next', 'noupd', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|next no=B3/B3/B3:|val=B3/B3/B3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'last', 'next', 'noupdset', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|next no=B3/B3/B3:|val=B3/T/B3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'last', 'next', 'act', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|next no=B3/B3/B3:|act=B3/B3/B3:B3 B3 S B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'last', 'next', 'delcur', 'V', 'open=B3/B3/B3:B3 B2 B1 A3 A2 A1|next no=B3/B3/B3:|val=B2/B2/B2:B3 [B3 ]B3 B2 B1 A3 A2 A1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_last_next_expression()
    begin
        Cell('all', 'B3', 'last', 'next', 'read', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|next no=B3/eB3/eB3:|ok=B3|res=');
        Cell('all', 'B3', 'last', 'next', 'nochg', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|next no=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'last', 'next', 'noupd', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|next no=B3/eB3/eB3:|val=B3/eB3/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'last', 'next', 'noupdset', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|next no=B3/eB3/eB3:|val=B3/eT/eB3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'last', 'next', 'act', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|next no=B3/eB3/eB3:|act=B3/eB3/eB3:B3 B3 S B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'last', 'next', 'delcur', 'E', 'open=B3/eB3/eB3:B3 B2 B1 A3 A2 A1|next no=B3/eB3/eB3:|val=B2/eB2/eB2:B3 [B3 ]B3 B2 B1 A3 A2 A1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure All_B3_last_next_function()
    begin
        Cell('all', 'B3', 'last', 'next', 'read', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|next no=B3/fB3:|ok=B3|res=');
        Cell('all', 'B3', 'last', 'next', 'nochg', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|next no=B3/fB3:|val=B3/fB3:B3 [B3 ]B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'last', 'next', 'noupd', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|next no=B3/fB3:|val=B3/fB3:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'last', 'next', 'noupdset', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|next no=B3/fB3:|val=B3/fT:B3 [B3 ]B3|ok=|res=');
        Cell('all', 'B3', 'last', 'next', 'act', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|next no=B3/fB3:|act=B3/fB3:B3 B3 S B3 B3 B2 B1 A3 A2 A1|ok=B3|res=');
        Cell('all', 'B3', 'last', 'next', 'delcur', 'F', 'open=B3/fB3:B3 B2 B1 A3 A2 A1|next no=B3/fB3:|val=B2/fB2:B3 [B3 ]B3 B2 B1 A3 A2 A1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_HEn()
    begin
        Cell('hand', 'B1', '', '', 'read', 'HEn', 'open=B1/true:B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'act', 'HEn', 'open=B1/true:B1 B2 B3 B1|act=B1/true:B1 S B1 B1 B2 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_prev_HEn()
    begin
        Cell('hand', 'B1', '', 'prev', 'read', 'HEn', 'open=B1/true:B1 B2 B3 B1|prev no=B1/true:|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'act', 'HEn', 'open=B1/true:B1 B2 B3 B1|prev no=B1/true:|act=B1/true:B1 S B1 B1 B2 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_next_HEn()
    begin
        Cell('hand', 'B1', '', 'next', 'read', 'HEn', 'open=B1/true:B1 B2 B3 B1|next=B2/false:|ok=B2|res=');
        Cell('hand', 'B1', '', 'next', 'act', 'HEn', 'open=B1/true:B1 B2 B3 B1|next=B2/false:|act=B2/false:B2 B2 S B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_HEn()
    begin
        Cell('hand', 'B2', '', '', 'read', 'HEn', 'open=B2/false:B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', '', '', 'act', 'HEn', 'open=B2/false:B2 B3 B2 B1|act=B2/false:B2 B2 S B2 B2 B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_prev_HEn()
    begin
        Cell('hand', 'B2', '', 'prev', 'read', 'HEn', 'open=B2/false:B2 B3 B2 B1|prev=B1/true:|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'act', 'HEn', 'open=B2/false:B2 B3 B2 B1|prev=B1/true:|act=B1/true:B1 S B1 B2 B1 B1 B2 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_next_HEn()
    begin
        Cell('hand', 'B2', '', 'next', 'read', 'HEn', 'open=B2/false:B2 B3 B2 B1|next=B3/true:|ok=B3|res=');
        Cell('hand', 'B2', '', 'next', 'act', 'HEn', 'open=B2/false:B2 B3 B2 B1|next=B3/true:|act=B3/true:B3 B3 S B3 B2 B3 B3 B2 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_HEn()
    begin
        Cell('hand', 'B3', '', '', 'read', 'HEn', 'open=B3/true:B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', '', 'act', 'HEn', 'open=B3/true:B3 B2 B1|act=B3/true:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_prev_HEn()
    begin
        Cell('hand', 'B3', '', 'prev', 'read', 'HEn', 'open=B3/true:B3 B2 B1|prev=B2/false:|ok=B2|res=');
        Cell('hand', 'B3', '', 'prev', 'act', 'HEn', 'open=B3/true:B3 B2 B1|prev=B2/false:|act=B2/false:B2 B2 S B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_next_HEn()
    begin
        Cell('hand', 'B3', '', 'next', 'read', 'HEn', 'open=B3/true:B3 B2 B1|next no=B3/true:|ok=B3|res=');
        Cell('hand', 'B3', '', 'next', 'act', 'HEn', 'open=B3/true:B3 B2 B1|next no=B3/true:|act=B3/true:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_HVi()
    begin
        Cell('hand', 'B1', '', '', 'read', 'HVi', 'open=B1/false:B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'act', 'HVi', 'open=B1/false:B1 B2 B3 B1|act=B1/false:B1 S B1 B1 B2 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_prev_HVi()
    begin
        Cell('hand', 'B1', '', 'prev', 'read', 'HVi', 'open=B1/false:B1 B2 B3 B1|prev no=B1/false:|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'act', 'HVi', 'open=B1/false:B1 B2 B3 B1|prev no=B1/false:|act=B1/false:B1 S B1 B1 B2 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_next_HVi()
    begin
        Cell('hand', 'B1', '', 'next', 'read', 'HVi', 'open=B1/false:B1 B2 B3 B1|next=B2/false:|ok=B2|res=');
        Cell('hand', 'B1', '', 'next', 'act', 'HVi', 'open=B1/false:B1 B2 B3 B1|next=B2/false:|act=B2/false:B2 B2 S B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_HVi()
    begin
        Cell('hand', 'B2', '', '', 'read', 'HVi', 'open=B2/false:B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', '', '', 'act', 'HVi', 'open=B2/false:B2 B3 B2 B1|act=B2/false:B2 B2 S B2 B2 B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_prev_HVi()
    begin
        Cell('hand', 'B2', '', 'prev', 'read', 'HVi', 'open=B2/false:B2 B3 B2 B1|prev=B1/false:|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'act', 'HVi', 'open=B2/false:B2 B3 B2 B1|prev=B1/false:|act=B1/false:B1 S B1 B2 B1 B1 B2 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_next_HVi()
    begin
        Cell('hand', 'B2', '', 'next', 'read', 'HVi', 'open=B2/false:B2 B3 B2 B1|next=B3/false:|ok=B3|res=');
        Cell('hand', 'B2', '', 'next', 'act', 'HVi', 'open=B2/false:B2 B3 B2 B1|next=B3/false:|act=B3/false:B3 B3 S B3 B2 B3 B3 B2 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_HVi()
    begin
        Cell('hand', 'B3', '', '', 'read', 'HVi', 'open=B3/false:B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', '', 'act', 'HVi', 'open=B3/false:B3 B2 B1|act=B3/false:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_prev_HVi()
    begin
        Cell('hand', 'B3', '', 'prev', 'read', 'HVi', 'open=B3/false:B3 B2 B1|prev=B2/false:|ok=B2|res=');
        Cell('hand', 'B3', '', 'prev', 'act', 'HVi', 'open=B3/false:B3 B2 B1|prev=B2/false:|act=B2/false:B2 B2 S B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_next_HVi()
    begin
        Cell('hand', 'B3', '', 'next', 'read', 'HVi', 'open=B3/false:B3 B2 B1|next no=B3/false:|ok=B3|res=');
        Cell('hand', 'B3', '', 'next', 'act', 'HVi', 'open=B3/false:B3 B2 B1|next no=B3/false:|act=B3/false:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_HEd()
    begin
        Cell('hand', 'B1', '', '', 'read', 'HEd', 'open=B1/true:B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'act', 'HEd', 'open=B1/true:B1 B2 B3 B1|act=B1/true:B1 S B1 B1 B2 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_prev_HEd()
    begin
        Cell('hand', 'B1', '', 'prev', 'read', 'HEd', 'open=B1/true:B1 B2 B3 B1|prev no=B1/true:|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'act', 'HEd', 'open=B1/true:B1 B2 B3 B1|prev no=B1/true:|act=B1/true:B1 S B1 B1 B2 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_next_HEd()
    begin
        Cell('hand', 'B1', '', 'next', 'read', 'HEd', 'open=B1/true:B1 B2 B3 B1|next=B2/false:|ok=B2|res=');
        Cell('hand', 'B1', '', 'next', 'act', 'HEd', 'open=B1/true:B1 B2 B3 B1|next=B2/false:|act=B2/false:B2 B2 S B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_HEd()
    begin
        Cell('hand', 'B2', '', '', 'read', 'HEd', 'open=B2/false:B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', '', '', 'act', 'HEd', 'open=B2/false:B2 B3 B2 B1|act=B2/false:B2 B2 S B2 B2 B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_prev_HEd()
    begin
        Cell('hand', 'B2', '', 'prev', 'read', 'HEd', 'open=B2/false:B2 B3 B2 B1|prev=B1/true:|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'act', 'HEd', 'open=B2/false:B2 B3 B2 B1|prev=B1/true:|act=B1/true:B1 S B1 B2 B1 B1 B2 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_next_HEd()
    begin
        Cell('hand', 'B2', '', 'next', 'read', 'HEd', 'open=B2/false:B2 B3 B2 B1|next=B3/true:|ok=B3|res=');
        Cell('hand', 'B2', '', 'next', 'act', 'HEd', 'open=B2/false:B2 B3 B2 B1|next=B3/true:|act=B3/true:B3 B3 S B3 B2 B3 B3 B2 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_HEd()
    begin
        Cell('hand', 'B3', '', '', 'read', 'HEd', 'open=B3/true:B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', '', 'act', 'HEd', 'open=B3/true:B3 B2 B1|act=B3/true:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_prev_HEd()
    begin
        Cell('hand', 'B3', '', 'prev', 'read', 'HEd', 'open=B3/true:B3 B2 B1|prev=B2/false:|ok=B2|res=');
        Cell('hand', 'B3', '', 'prev', 'act', 'HEd', 'open=B3/true:B3 B2 B1|prev=B2/false:|act=B2/false:B2 B2 S B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_next_HEd()
    begin
        Cell('hand', 'B3', '', 'next', 'read', 'HEd', 'open=B3/true:B3 B2 B1|next no=B3/true:|ok=B3|res=');
        Cell('hand', 'B3', '', 'next', 'act', 'HEd', 'open=B3/true:B3 B2 B1|next no=B3/true:|act=B3/true:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_HCap()
    begin
        Cell('hand', 'B1', '', '', 'read', 'HCap', 'open=B1/B1:B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'act', 'HCap', 'open=B1/B1:B1 B2 B3 B1|act=B1/B1:B1 S B1 B1 B2 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_prev_HCap()
    begin
        Cell('hand', 'B1', '', 'prev', 'read', 'HCap', 'open=B1/B1:B1 B2 B3 B1|prev no=B1/B1:|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'act', 'HCap', 'open=B1/B1:B1 B2 B3 B1|prev no=B1/B1:|act=B1/B1:B1 S B1 B1 B2 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_next_HCap()
    begin
        Cell('hand', 'B1', '', 'next', 'read', 'HCap', 'open=B1/B1:B1 B2 B3 B1|next=B2/B1:|ok=B2|res=');
        Cell('hand', 'B1', '', 'next', 'act', 'HCap', 'open=B1/B1:B1 B2 B3 B1|next=B2/B1:|act=B2/B1:B2 B2 S B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_HCap()
    begin
        Cell('hand', 'B2', '', '', 'read', 'HCap', 'open=B2/B1:B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', '', '', 'act', 'HCap', 'open=B2/B1:B2 B3 B2 B1|act=B2/B1:B2 B2 S B2 B2 B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_prev_HCap()
    begin
        Cell('hand', 'B2', '', 'prev', 'read', 'HCap', 'open=B2/B1:B2 B3 B2 B1|prev=B1/B1:|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'act', 'HCap', 'open=B2/B1:B2 B3 B2 B1|prev=B1/B1:|act=B1/B1:B1 S B1 B2 B1 B1 B2 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_next_HCap()
    begin
        Cell('hand', 'B2', '', 'next', 'read', 'HCap', 'open=B2/B1:B2 B3 B2 B1|next=B3/B1:|ok=B3|res=');
        Cell('hand', 'B2', '', 'next', 'act', 'HCap', 'open=B2/B1:B2 B3 B2 B1|next=B3/B1:|act=B3/B1:B3 B3 S B3 B2 B3 B3 B2 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_HCap()
    begin
        Cell('hand', 'B3', '', '', 'read', 'HCap', 'open=B3/B1:B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', '', 'act', 'HCap', 'open=B3/B1:B3 B2 B1|act=B3/B1:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_prev_HCap()
    begin
        Cell('hand', 'B3', '', 'prev', 'read', 'HCap', 'open=B3/B1:B3 B2 B1|prev=B2/B1:|ok=B2|res=');
        Cell('hand', 'B3', '', 'prev', 'act', 'HCap', 'open=B3/B1:B3 B2 B1|prev=B2/B1:|act=B2/B1:B2 B2 S B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_next_HCap()
    begin
        Cell('hand', 'B3', '', 'next', 'read', 'HCap', 'open=B3/B1:B3 B2 B1|next no=B3/B1:|ok=B3|res=');
        Cell('hand', 'B3', '', 'next', 'act', 'HCap', 'open=B3/B1:B3 B2 B1|next no=B3/B1:|act=B3/B1:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_ActEn()
    begin
        Cell('hand', 'B1', '', '', 'read', 'ActEn', 'open=B1/true:B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'act', 'ActEn', 'open=B1/true:B1 B2 B3 B1|act=B1/true:B1 S B1 B1 B2 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_prev_ActEn()
    begin
        Cell('hand', 'B1', '', 'prev', 'read', 'ActEn', 'open=B1/true:B1 B2 B3 B1|prev no=B1/true:|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'act', 'ActEn', 'open=B1/true:B1 B2 B3 B1|prev no=B1/true:|act=B1/true:B1 S B1 B1 B2 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_next_ActEn()
    begin
        Cell('hand', 'B1', '', 'next', 'read', 'ActEn', 'open=B1/true:B1 B2 B3 B1|next=B2/false:|ok=B2|res=');
        Cell('hand', 'B1', '', 'next', 'act', 'ActEn', 'open=B1/true:B1 B2 B3 B1|next=B2/false:|act=B2/false:B2 B2 S B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_ActEn()
    begin
        Cell('hand', 'B2', '', '', 'read', 'ActEn', 'open=B2/false:B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', '', '', 'act', 'ActEn', 'open=B2/false:B2 B3 B2 B1|act=B2/false:B2 B2 S B2 B2 B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_prev_ActEn()
    begin
        Cell('hand', 'B2', '', 'prev', 'read', 'ActEn', 'open=B2/false:B2 B3 B2 B1|prev=B1/true:|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'act', 'ActEn', 'open=B2/false:B2 B3 B2 B1|prev=B1/true:|act=B1/true:B1 S B1 B2 B1 B1 B2 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_next_ActEn()
    begin
        Cell('hand', 'B2', '', 'next', 'read', 'ActEn', 'open=B2/false:B2 B3 B2 B1|next=B3/true:|ok=B3|res=');
        Cell('hand', 'B2', '', 'next', 'act', 'ActEn', 'open=B2/false:B2 B3 B2 B1|next=B3/true:|act=B3/true:B3 B3 S B3 B2 B3 B3 B2 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_ActEn()
    begin
        Cell('hand', 'B3', '', '', 'read', 'ActEn', 'open=B3/true:B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', '', 'act', 'ActEn', 'open=B3/true:B3 B2 B1|act=B3/true:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_prev_ActEn()
    begin
        Cell('hand', 'B3', '', 'prev', 'read', 'ActEn', 'open=B3/true:B3 B2 B1|prev=B2/false:|ok=B2|res=');
        Cell('hand', 'B3', '', 'prev', 'act', 'ActEn', 'open=B3/true:B3 B2 B1|prev=B2/false:|act=B2/false:B2 B2 S B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_next_ActEn()
    begin
        Cell('hand', 'B3', '', 'next', 'read', 'ActEn', 'open=B3/true:B3 B2 B1|next no=B3/true:|ok=B3|res=');
        Cell('hand', 'B3', '', 'next', 'act', 'ActEn', 'open=B3/true:B3 B2 B1|next no=B3/true:|act=B3/true:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_REn()
    begin
        Cell('hand', 'B1', '', '', 'read', 'REn', 'open=B1/true:B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'act', 'REn', 'open=B1/true:B1 B2 B3 B1|act=B1/true:B1 S B1 B1 B2 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_prev_REn()
    begin
        Cell('hand', 'B1', '', 'prev', 'read', 'REn', 'open=B1/true:B1 B2 B3 B1|prev no=B1/true:|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'act', 'REn', 'open=B1/true:B1 B2 B3 B1|prev no=B1/true:|act=B1/true:B1 S B1 B1 B2 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_next_REn()
    begin
        Cell('hand', 'B1', '', 'next', 'read', 'REn', 'open=B1/true:B1 B2 B3 B1|next=B2/false:|ok=B2|res=');
        Cell('hand', 'B1', '', 'next', 'act', 'REn', 'open=B1/true:B1 B2 B3 B1|next=B2/false:|act=B2/false:B2 B2 S B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_REn()
    begin
        Cell('hand', 'B2', '', '', 'read', 'REn', 'open=B2/false:B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', '', '', 'act', 'REn', 'open=B2/false:B2 B3 B2 B1|act=B2/false:B2 B2 S B2 B2 B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_prev_REn()
    begin
        Cell('hand', 'B2', '', 'prev', 'read', 'REn', 'open=B2/false:B2 B3 B2 B1|prev=B1/true:|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'act', 'REn', 'open=B2/false:B2 B3 B2 B1|prev=B1/true:|act=B1/true:B1 S B1 B2 B1 B1 B2 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_next_REn()
    begin
        Cell('hand', 'B2', '', 'next', 'read', 'REn', 'open=B2/false:B2 B3 B2 B1|next=B3/true:|ok=B3|res=');
        Cell('hand', 'B2', '', 'next', 'act', 'REn', 'open=B2/false:B2 B3 B2 B1|next=B3/true:|act=B3/true:B3 B3 S B3 B2 B3 B3 B2 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_REn()
    begin
        Cell('hand', 'B3', '', '', 'read', 'REn', 'open=B3/true:B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', '', 'act', 'REn', 'open=B3/true:B3 B2 B1|act=B3/true:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_prev_REn()
    begin
        Cell('hand', 'B3', '', 'prev', 'read', 'REn', 'open=B3/true:B3 B2 B1|prev=B2/false:|ok=B2|res=');
        Cell('hand', 'B3', '', 'prev', 'act', 'REn', 'open=B3/true:B3 B2 B1|prev=B2/false:|act=B2/false:B2 B2 S B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_next_REn()
    begin
        Cell('hand', 'B3', '', 'next', 'read', 'REn', 'open=B3/true:B3 B2 B1|next no=B3/true:|ok=B3|res=');
        Cell('hand', 'B3', '', 'next', 'act', 'REn', 'open=B3/true:B3 B2 B1|next no=B3/true:|act=B3/true:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_REd()
    begin
        Cell('hand', 'B1', '', '', 'read', 'REd', 'open=B1/true:B1 B2 B3 B1|ok=|res=');
        Cell('hand', 'B1', '', '', 'act', 'REd', 'open=B1/true:B1 B2 B3 B1|act=B1/true:B1 S B1 B1 B2 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_prev_REd()
    begin
        Cell('hand', 'B1', '', 'prev', 'read', 'REd', 'open=B1/true:B1 B2 B3 B1|prev no=B1/true:|ok=|res=');
        Cell('hand', 'B1', '', 'prev', 'act', 'REd', 'open=B1/true:B1 B2 B3 B1|prev no=B1/true:|act=B1/true:B1 S B1 B1 B2 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B1_stay_next_REd()
    begin
        Cell('hand', 'B1', '', 'next', 'read', 'REd', 'open=B1/true:B1 B2 B3 B1|next=B2/false:|ok=B2|res=');
        Cell('hand', 'B1', '', 'next', 'act', 'REd', 'open=B1/true:B1 B2 B3 B1|next=B2/false:|act=B2/false:B2 B2 S B2 B1 B2 B2 B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_REd()
    begin
        Cell('hand', 'B2', '', '', 'read', 'REd', 'open=B2/false:B2 B3 B2 B1|ok=B2|res=');
        Cell('hand', 'B2', '', '', 'act', 'REd', 'open=B2/false:B2 B3 B2 B1|act=B2/false:B2 B2 S B2 B2 B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_prev_REd()
    begin
        Cell('hand', 'B2', '', 'prev', 'read', 'REd', 'open=B2/false:B2 B3 B2 B1|prev=B1/true:|ok=|res=');
        Cell('hand', 'B2', '', 'prev', 'act', 'REd', 'open=B2/false:B2 B3 B2 B1|prev=B1/true:|act=B1/true:B1 S B1 B2 B1 B1 B2 B3 B1|ok=|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B2_stay_next_REd()
    begin
        Cell('hand', 'B2', '', 'next', 'read', 'REd', 'open=B2/false:B2 B3 B2 B1|next=B3/true:|ok=B3|res=');
        Cell('hand', 'B2', '', 'next', 'act', 'REd', 'open=B2/false:B2 B3 B2 B1|next=B3/true:|act=B3/true:B3 B3 S B3 B2 B3 B3 B2 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_REd()
    begin
        Cell('hand', 'B3', '', '', 'read', 'REd', 'open=B3/true:B3 B2 B1|ok=B3|res=');
        Cell('hand', 'B3', '', '', 'act', 'REd', 'open=B3/true:B3 B2 B1|act=B3/true:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_prev_REd()
    begin
        Cell('hand', 'B3', '', 'prev', 'read', 'REd', 'open=B3/true:B3 B2 B1|prev=B2/false:|ok=B2|res=');
        Cell('hand', 'B3', '', 'prev', 'act', 'REd', 'open=B3/true:B3 B2 B1|prev=B2/false:|act=B2/false:B2 B2 S B2 B3 B2 B2 B3 B2 B1|ok=B2|res=');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure Hand_B3_stay_next_REd()
    begin
        Cell('hand', 'B3', '', 'next', 'read', 'REd', 'open=B3/true:B3 B2 B1|next no=B3/true:|ok=B3|res=');
        Cell('hand', 'B3', '', 'next', 'act', 'REd', 'open=B3/true:B3 B2 B1|next no=B3/true:|act=B3/true:B3 B3 S B3 B3 B2 B1|ok=B3|res=');
    end;

    local procedure Cell(Source: Text; Start: Text; Pos: Text; NewWalk: Text; Step: Text; NewProp: Text; Expected: Text)
    var
        TempLine: Record "LT WR2 Line" temporary;
    begin
        Out := '';
        Mode := Step;
        Walk := NewWalk;
        Prop := NewProp;
        Log.Take();
        Cfg.Set(Step, '', Pos);
        Fill(TempLine);
        if Source = 'hand' then
            TempLine.SetRange("Document No.", 'P2');
        TempLine.SetRange(Tag, Start);
        TempLine.FindFirst();
        TempLine.SetRange(Tag);
        if not TryRun(TempLine) then
            Out += '|error ' + GetLastErrorText();
        Out += '|res=' + Log.Take();
        if DelChr(Out, '>', ' ') <> Expected then
            Error('%1 is %2', Step, Out);
    end;

    [TryFunction]
    local procedure TryRun(var TempLine: Record "LT WR2 Line" temporary)
    begin
        Page.RunModal(Page::"LT WR3 S LPlusRep", TempLine);
    end;

    local procedure Fill(var TempLine: Record "LT WR2 Line" temporary)
    var
        N: Integer;
        Doc: Integer;
    begin
        for Doc := 1 to 2 do
            for N := 1 to 3 do begin
                TempLine.Init();
                TempLine."Document No." := 'P' + Format(Doc);
                TempLine."Line No." := N * 10000;
                TempLine.Tag := CopyStr('AB', Doc, 1) + Format(N);
                TempLine.Insert();
            end;
    end;

    local procedure Shown(var P: TestPage "LT WR3 S LPlusRep"): Text
    var
        T: Text;
    begin
        T := P.Tag.Value();
        case Prop of
            'V':
                exit(T + '/' + P.HV.Value() + '/' + P.RV.Value());
            'E':
                exit(T + '/' + P.HE.Value() + '/' + P.RE.Value());
            'F':
                exit(T + '/' + P.HF.Value());
            'HEn':
                exit(T + '/' + Format(P.HEn.Enabled(), 0, 9));
            'HVi':
                exit(T + '/' + Format(P.HVi.Visible(), 0, 9));
            'HEd':
                exit(T + '/' + Format(P.HEd.Editable(), 0, 9));
            'HCap':
                exit(T + '/' + P.HCap.Caption());
            'ActEn':
                exit(T + '/' + Format(P.OddAction.Enabled(), 0, 9));
            'REn':
                exit(T + '/' + Format(P.REn.Enabled(), 0, 9));
            'REd':
                exit(T + '/' + Format(P.REd.Editable(), 0, 9));
        end;
        if (P.HV.Value() = T) and (P.HE.Value() = 'e' + T) and (P.HF.Value() = 'f' + T) and (P.RV.Value() = T) and (P.RE.Value() = 'e' + T) then
            exit(T);
        exit(T + '/' + P.HV.Value() + '/' + P.HE.Value() + '/' + P.HF.Value() + '/' + P.RV.Value() + '/' + P.RE.Value());
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "LT WR3 S LPlusRep")
    begin
        Out += 'open=' + Shown(P) + ':' + Log.Take();
        case Walk of
            'prev':
                if P.Previous() then
                    Out += '|prev=' + Shown(P) + ':' + Log.Take()
                else
                    Out += '|prev no=' + Shown(P) + ':' + Log.Take();
            'next':
                if P.Next() then
                    Out += '|next=' + Shown(P) + ':' + Log.Take()
                else
                    Out += '|next no=' + Shown(P) + ':' + Log.Take();
        end;
        case Mode of
            'read':
                ;
            'act':
                begin
                    P.SeeAction.Invoke();
                    Out += '|act=' + Shown(P) + ':' + Log.Take();
                end;
            else begin
                P.OrderNoFld.SetValue('X');
                Out += '|val=' + Shown(P) + ':' + Log.Take();
            end;
        end;
        P.OK().Invoke();
        Out += '|ok=' + Log.Take();
    end;
}
