// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpart/testpart-data-type
// Scope: in-scope
// Fixtures used: LT PRH Header/Line/Log/Rows and LT PRH Part C (PartReadsAtHostStepObjects.al), Assert
// local object: one host page per page type, because the page type is under test.
// Measures what a TestPage reads from a subpage part around a host step, for part C, without OnAfterGetCurrRecord:
// which row the part stands on and which triggers ran, step by step. One test per cell.
// The expected text holds one piece per step: |step=result:triggers. A trigger reads
// name(Header.Row<xHeader.xRow); an h prefix is a host trigger; N = OnNewRecord, g = OnAfterGetRecord,
// c = OnAfterGetCurrRecord. The last piece lists the stored headers and the number of stored lines.
// Every expected text is the answer of BC 28.5; other versions are checked by the corpus CI.
// BC versions: 28.5 local; 27 and 29 by the corpus CI.

page 70212 "LT PRH List C"
{
    PageType = List;
    SourceTable = "LT PRH Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Headers)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT PRH Part C")
            {
                ApplicationArea = All;
                SubPageLink = "Header Code" = field("Code");
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('hN', Rec."Code", 0, xRec."Code", 0);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('hg', Rec."Code", 0, xRec."Code", 0);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc', Rec."Code", 0, xRec."Code", 0);
    end;

    var
        Log: Codeunit "LT PRH Log";
}

codeunit 70213 "LT PRH T List C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PRH Log";

    [Test]
    procedure Edit_prev_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'next;rval;prev;rval;first;rval;pprev;rval', 'List host, part C, Edit_prev_1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.1<H2.1)' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|pprev=No:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_first_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'last;rval;first;rval;pnext;rval', 'List host, part C, Edit_first_1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0)' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H1.0) g(H3.1<H1.1)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.1<H3.1)' +
            '|rval=H1,row1:' +
            '|pnext=Yes:N(H1.0<H1.1) n' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_prev_2()
    begin
        Check('H1:2,H2:2,H3:2', false, 'next;rval;prev;rval;first;rval;pprev;rval', 'List host, part C, Edit_prev_2',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.1<H2.2)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.2<H2.1) g(H1.1<H1.2)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|pprev=Yes:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/6');
    end;

    [Test]
    procedure Edit_first_2()
    begin
        Check('H1:2,H2:2,H3:2', false, 'last;rval;first;rval;pnext;rval', 'List host, part C, Edit_first_2',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2)' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.2<H3.1) g(H3.1<H3.2)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.2<H3.1) g(H1.1<H1.2)' +
            '|rval=H1,row2:' +
            '|pnext=Yes:N(H1.0<H1.2) n' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/6');
    end;

    [Test]
    procedure Edit_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'next;rval;prev;rval;first;rval;pprev;rval', 'List host, part C, Edit_prev_3',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|first=Yes:' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:g(H1.2<H1.1)' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure Edit_first_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'last;rval;first;rval;pnext;rval', 'List host, part C, Edit_first_3',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|pnext=Yes:N(H1.0<H1.3) n' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_prev_1()
    begin
        Check('H1:1,H2:1,H3:1', true, 'next;rval;prev;rval;first;rval;pprev;rval', 'List host, part C, View_prev_1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.1<H2.1)' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|pprev=No:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure View_first_1()
    begin
        Check('H1:1,H2:1,H3:1', true, 'last;rval;first;rval;pnext;rval', 'List host, part C, View_first_1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0)' +
            '|last=Yes:hg(H3.0<H1.0) hg(H3.0<H3.0) hc(H3.0<H1.0) g(H3.1<H1.1)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.1<H3.1)' +
            '|rval=H1,row1:' +
            '|pnext=No:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure View_prev_2()
    begin
        Check('H1:2,H2:2,H3:2', true, 'next;rval;prev;rval;first;rval;pprev;rval', 'List host, part C, View_prev_2',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.1<H2.2)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.2<H2.1) g(H1.1<H1.2)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|pprev=Yes:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/6');
    end;

    [Test]
    procedure View_first_2()
    begin
        Check('H1:2,H2:2,H3:2', true, 'last;rval;first;rval;pnext;rval', 'List host, part C, View_first_2',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2)' +
            '|last=Yes:hg(H3.0<H1.0) hg(H3.0<H3.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.2<H3.1) g(H3.1<H3.2)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.2<H3.1) g(H1.1<H1.2)' +
            '|rval=H1,row2:' +
            '|pnext=No:' +
            '|rval=H1,row2:' +
            '|close:g(H1.2<H1.1)' +
            '|rows:[H1,nm][H2,nm][H3,nm]/6');
    end;

    [Test]
    procedure View_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'next;rval;prev;rval;first;rval;pprev;rval', 'List host, part C, View_prev_3',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|first=Yes:' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:g(H1.2<H1.1)' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_first_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'last;rval;first;rval;pnext;rval', 'List host, part C, View_first_3',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|last=Yes:hg(H3.0<H1.0) hg(H3.0<H3.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|pnext=No:' +
            '|rval=H1,row3:' +
            '|close:g(H1.3<H1.1)' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    local procedure Check(Hosts: Text; ViewMode: Boolean; Steps: Text; Cell: Text; Expected: Text)
    var
        Rows: Codeunit "LT PRH Rows";
        P: TestPage "LT PRH List C";
        What: Text;
        Result: Text;
    begin
        Rows.Seed(Hosts);
        Log.Reset();
        if ViewMode then
            P.OpenView()
        else
            P.OpenEdit();
        Log.Note('open');
        foreach What in Steps.Split(';') do begin
            Result := Act(P, What);
            Log.Note(What + '=' + Result);
        end;
        P.Close();
        Log.Note('close');
        Assert.AreEqual(Expected, Log.All() + '|rows:' + Rows.Stored(), Cell);
    end;

    local procedure Act(var P: TestPage "LT PRH List C"; What: Text) R: Text
    begin
        case true of
            What = 'first':
                R := Format(P.First());
            What = 'last':
                R := Format(P.Last());
            What = 'next':
                R := Format(P.Next());
            What = 'prev':
                R := Format(P.Previous());
            What = 'pnext':
                R := Format(P.Lines.Next());
            What = 'pprev':
                R := Format(P.Lines.Previous());
            What = 'rval':
                R := P.Lines.HC.Value() + ',' + P.Lines.Descr.Value();
        end;
    end;
}

page 70213 "LT PRH Card C"
{
    PageType = Card;
    SourceTable = "LT PRH Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            part(Lines; "LT PRH Part C")
            {
                ApplicationArea = All;
                SubPageLink = "Header Code" = field("Code");
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('hN', Rec."Code", 0, xRec."Code", 0);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('hg', Rec."Code", 0, xRec."Code", 0);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc', Rec."Code", 0, xRec."Code", 0);
    end;

    var
        Log: Codeunit "LT PRH Log";
}

codeunit 70214 "LT PRH T Card C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PRH Log";

    [Test]
    procedure Edit_prev_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'next;rval;prev;rval;first;rval;pprev;rval', 'Card host, part C, Edit_prev_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.1<H2.1)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|pprev=No:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_first_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'last;rval;first;rval;pnext;rval', 'Card host, part C, Edit_first_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.1)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1)' +
            '|rval=H1,row1:' +
            '|pnext=Yes:N(H1.0<H1.1) n' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_prev_2()
    begin
        Check('H1:2,H2:2,H3:2', false, 'next;rval;prev;rval;first;rval;pprev;rval', 'Card host, part C, Edit_prev_2',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.1<H2.2)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.2<H2.1) g(H1.1<H1.2)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|pprev=Yes:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/6');
    end;

    [Test]
    procedure Edit_first_2()
    begin
        Check('H1:2,H2:2,H3:2', false, 'last;rval;first;rval;pnext;rval', 'Card host, part C, Edit_first_2',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.2<H3.1) g(H3.1<H3.2)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.2<H3.1) g(H1.1<H1.2)' +
            '|rval=H1,row2:' +
            '|pnext=Yes:N(H1.0<H1.2) n' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/6');
    end;

    [Test]
    procedure Edit_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'next;rval;prev;rval;first;rval;pprev;rval', 'Card host, part C, Edit_prev_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:g(H1.2<H1.1)' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure Edit_first_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'last;rval;first;rval;pnext;rval', 'Card host, part C, Edit_first_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|pnext=Yes:N(H1.0<H1.3) n' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_prev_1()
    begin
        Check('H1:1,H2:1,H3:1', true, 'next;rval;prev;rval;first;rval;pprev;rval', 'Card host, part C, View_prev_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.1<H2.1)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|pprev=No:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure View_first_1()
    begin
        Check('H1:1,H2:1,H3:1', true, 'last;rval;first;rval;pnext;rval', 'Card host, part C, View_first_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.1)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1)' +
            '|rval=H1,row1:' +
            '|pnext=No:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure View_prev_2()
    begin
        Check('H1:2,H2:2,H3:2', true, 'next;rval;prev;rval;first;rval;pprev;rval', 'Card host, part C, View_prev_2',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.1<H2.2)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.2<H2.1) g(H1.1<H1.2)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|pprev=Yes:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/6');
    end;

    [Test]
    procedure View_first_2()
    begin
        Check('H1:2,H2:2,H3:2', true, 'last;rval;first;rval;pnext;rval', 'Card host, part C, View_first_2',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.2<H3.1) g(H3.1<H3.2)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.2<H3.1) g(H1.1<H1.2)' +
            '|rval=H1,row2:' +
            '|pnext=No:' +
            '|rval=H1,row2:' +
            '|close:g(H1.2<H1.1)' +
            '|rows:[H1,nm][H2,nm][H3,nm]/6');
    end;

    [Test]
    procedure View_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'next;rval;prev;rval;first;rval;pprev;rval', 'Card host, part C, View_prev_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:g(H1.2<H1.1)' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_first_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'last;rval;first;rval;pnext;rval', 'Card host, part C, View_first_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|pnext=No:' +
            '|rval=H1,row3:' +
            '|close:g(H1.3<H1.1)' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    local procedure Check(Hosts: Text; ViewMode: Boolean; Steps: Text; Cell: Text; Expected: Text)
    var
        Rows: Codeunit "LT PRH Rows";
        P: TestPage "LT PRH Card C";
        What: Text;
        Result: Text;
    begin
        Rows.Seed(Hosts);
        Log.Reset();
        if ViewMode then
            P.OpenView()
        else
            P.OpenEdit();
        Log.Note('open');
        foreach What in Steps.Split(';') do begin
            Result := Act(P, What);
            Log.Note(What + '=' + Result);
        end;
        P.Close();
        Log.Note('close');
        Assert.AreEqual(Expected, Log.All() + '|rows:' + Rows.Stored(), Cell);
    end;

    local procedure Act(var P: TestPage "LT PRH Card C"; What: Text) R: Text
    begin
        case true of
            What = 'first':
                R := Format(P.First());
            What = 'last':
                R := Format(P.Last());
            What = 'next':
                R := Format(P.Next());
            What = 'prev':
                R := Format(P.Previous());
            What = 'pnext':
                R := Format(P.Lines.Next());
            What = 'pprev':
                R := Format(P.Lines.Previous());
            What = 'rval':
                R := P.Lines.HC.Value() + ',' + P.Lines.Descr.Value();
        end;
    end;
}

page 70214 "LT PRH Doc C"
{
    PageType = Document;
    SourceTable = "LT PRH Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            part(Lines; "LT PRH Part C")
            {
                ApplicationArea = All;
                SubPageLink = "Header Code" = field("Code");
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('hN', Rec."Code", 0, xRec."Code", 0);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('hg', Rec."Code", 0, xRec."Code", 0);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc', Rec."Code", 0, xRec."Code", 0);
    end;

    var
        Log: Codeunit "LT PRH Log";
}

codeunit 70215 "LT PRH T Doc C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PRH Log";

    [Test]
    procedure Edit_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'next;rval;prev;rval;first;rval;pprev;rval', 'Doc host, part C, Edit_prev_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:g(H1.2<H1.1)' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure Edit_first_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'last;rval;first;rval;pnext;rval', 'Doc host, part C, Edit_first_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|pnext=Yes:N(H1.0<H1.3) n' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'next;rval;prev;rval;first;rval;pprev;rval', 'Doc host, part C, View_prev_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:g(H1.2<H1.1)' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_first_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'last;rval;first;rval;pnext;rval', 'Doc host, part C, View_first_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|pnext=No:' +
            '|rval=H1,row3:' +
            '|close:g(H1.3<H1.1)' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    local procedure Check(Hosts: Text; ViewMode: Boolean; Steps: Text; Cell: Text; Expected: Text)
    var
        Rows: Codeunit "LT PRH Rows";
        P: TestPage "LT PRH Doc C";
        What: Text;
        Result: Text;
    begin
        Rows.Seed(Hosts);
        Log.Reset();
        if ViewMode then
            P.OpenView()
        else
            P.OpenEdit();
        Log.Note('open');
        foreach What in Steps.Split(';') do begin
            Result := Act(P, What);
            Log.Note(What + '=' + Result);
        end;
        P.Close();
        Log.Note('close');
        Assert.AreEqual(Expected, Log.All() + '|rows:' + Rows.Stored(), Cell);
    end;

    local procedure Act(var P: TestPage "LT PRH Doc C"; What: Text) R: Text
    begin
        case true of
            What = 'first':
                R := Format(P.First());
            What = 'last':
                R := Format(P.Last());
            What = 'next':
                R := Format(P.Next());
            What = 'prev':
                R := Format(P.Previous());
            What = 'pnext':
                R := Format(P.Lines.Next());
            What = 'pprev':
                R := Format(P.Lines.Previous());
            What = 'rval':
                R := P.Lines.HC.Value() + ',' + P.Lines.Descr.Value();
        end;
    end;
}

page 70215 "LT PRH Wksh C"
{
    PageType = Worksheet;
    SourceTable = "LT PRH Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Headers)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT PRH Part C")
            {
                ApplicationArea = All;
                SubPageLink = "Header Code" = field("Code");
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('hN', Rec."Code", 0, xRec."Code", 0);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('hg', Rec."Code", 0, xRec."Code", 0);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc', Rec."Code", 0, xRec."Code", 0);
    end;

    var
        Log: Codeunit "LT PRH Log";
}

codeunit 70216 "LT PRH T Wksh C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PRH Log";

    [Test]
    procedure Edit_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'next;rval;prev;rval;first;rval;pprev;rval', 'Wksh host, part C, Edit_prev_3',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|first=Yes:' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:g(H1.2<H1.1)' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure Edit_first_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'last;rval;first;rval;pnext;rval', 'Wksh host, part C, Edit_first_3',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|pnext=Yes:N(H1.0<H1.3) n' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'next;rval;prev;rval;first;rval;pprev;rval', 'Wksh host, part C, View_prev_3',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|first=Yes:' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:g(H1.2<H1.1)' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_first_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'last;rval;first;rval;pnext;rval', 'Wksh host, part C, View_first_3',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|pnext=Yes:N(H1.0<H1.3) n' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    local procedure Check(Hosts: Text; ViewMode: Boolean; Steps: Text; Cell: Text; Expected: Text)
    var
        Rows: Codeunit "LT PRH Rows";
        P: TestPage "LT PRH Wksh C";
        What: Text;
        Result: Text;
    begin
        Rows.Seed(Hosts);
        Log.Reset();
        if ViewMode then
            P.OpenView()
        else
            P.OpenEdit();
        Log.Note('open');
        foreach What in Steps.Split(';') do begin
            Result := Act(P, What);
            Log.Note(What + '=' + Result);
        end;
        P.Close();
        Log.Note('close');
        Assert.AreEqual(Expected, Log.All() + '|rows:' + Rows.Stored(), Cell);
    end;

    local procedure Act(var P: TestPage "LT PRH Wksh C"; What: Text) R: Text
    begin
        case true of
            What = 'first':
                R := Format(P.First());
            What = 'last':
                R := Format(P.Last());
            What = 'next':
                R := Format(P.Next());
            What = 'prev':
                R := Format(P.Previous());
            What = 'pnext':
                R := Format(P.Lines.Next());
            What = 'pprev':
                R := Format(P.Lines.Previous());
            What = 'rval':
                R := P.Lines.HC.Value() + ',' + P.Lines.Descr.Value();
        end;
    end;
}

page 70216 "LT PRH ListPlus C"
{
    PageType = ListPlus;
    SourceTable = "LT PRH Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            part(Lines; "LT PRH Part C")
            {
                ApplicationArea = All;
                SubPageLink = "Header Code" = field("Code");
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('hN', Rec."Code", 0, xRec."Code", 0);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('hg', Rec."Code", 0, xRec."Code", 0);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc', Rec."Code", 0, xRec."Code", 0);
    end;

    var
        Log: Codeunit "LT PRH Log";
}

codeunit 70217 "LT PRH T ListPlus C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PRH Log";

    [Test]
    procedure Edit_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'next;rval;prev;rval;first;rval;pprev;rval', 'ListPlus host, part C, Edit_prev_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:g(H1.2<H1.1)' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure Edit_first_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'last;rval;first;rval;pnext;rval', 'ListPlus host, part C, Edit_first_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|pnext=Yes:N(H1.0<H1.3) n' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'next;rval;prev;rval;first;rval;pprev;rval', 'ListPlus host, part C, View_prev_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:g(H1.2<H1.1)' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_first_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'last;rval;first;rval;pnext;rval', 'ListPlus host, part C, View_first_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|pnext=No:' +
            '|rval=H1,row3:' +
            '|close:g(H1.3<H1.1)' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    local procedure Check(Hosts: Text; ViewMode: Boolean; Steps: Text; Cell: Text; Expected: Text)
    var
        Rows: Codeunit "LT PRH Rows";
        P: TestPage "LT PRH ListPlus C";
        What: Text;
        Result: Text;
    begin
        Rows.Seed(Hosts);
        Log.Reset();
        if ViewMode then
            P.OpenView()
        else
            P.OpenEdit();
        Log.Note('open');
        foreach What in Steps.Split(';') do begin
            Result := Act(P, What);
            Log.Note(What + '=' + Result);
        end;
        P.Close();
        Log.Note('close');
        Assert.AreEqual(Expected, Log.All() + '|rows:' + Rows.Stored(), Cell);
    end;

    local procedure Act(var P: TestPage "LT PRH ListPlus C"; What: Text) R: Text
    begin
        case true of
            What = 'first':
                R := Format(P.First());
            What = 'last':
                R := Format(P.Last());
            What = 'next':
                R := Format(P.Next());
            What = 'prev':
                R := Format(P.Previous());
            What = 'pnext':
                R := Format(P.Lines.Next());
            What = 'pprev':
                R := Format(P.Lines.Previous());
            What = 'rval':
                R := P.Lines.HC.Value() + ',' + P.Lines.Descr.Value();
        end;
    end;
}

page 70217 "LT PRH NoType C"
{
    SourceTable = "LT PRH Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            part(Lines; "LT PRH Part C")
            {
                ApplicationArea = All;
                SubPageLink = "Header Code" = field("Code");
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('hN', Rec."Code", 0, xRec."Code", 0);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('hg', Rec."Code", 0, xRec."Code", 0);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc', Rec."Code", 0, xRec."Code", 0);
    end;

    var
        Log: Codeunit "LT PRH Log";
}

codeunit 70218 "LT PRH T NoType C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PRH Log";

    [Test]
    procedure Edit_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'next;rval;prev;rval;first;rval;pprev;rval', 'NoType host, part C, Edit_prev_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:g(H1.2<H1.1)' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure Edit_first_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'last;rval;first;rval;pnext;rval', 'NoType host, part C, Edit_first_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|pnext=Yes:N(H1.0<H1.3) n' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'next;rval;prev;rval;first;rval;pprev;rval', 'NoType host, part C, View_prev_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:g(H1.2<H1.1)' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_first_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'last;rval;first;rval;pnext;rval', 'NoType host, part C, View_first_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2)' +
            '|rval=H1,row3:' +
            '|pnext=No:' +
            '|rval=H1,row3:' +
            '|close:g(H1.3<H1.1)' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    local procedure Check(Hosts: Text; ViewMode: Boolean; Steps: Text; Cell: Text; Expected: Text)
    var
        Rows: Codeunit "LT PRH Rows";
        P: TestPage "LT PRH NoType C";
        What: Text;
        Result: Text;
    begin
        Rows.Seed(Hosts);
        Log.Reset();
        if ViewMode then
            P.OpenView()
        else
            P.OpenEdit();
        Log.Note('open');
        foreach What in Steps.Split(';') do begin
            Result := Act(P, What);
            Log.Note(What + '=' + Result);
        end;
        P.Close();
        Log.Note('close');
        Assert.AreEqual(Expected, Log.All() + '|rows:' + Rows.Stored(), Cell);
    end;

    local procedure Act(var P: TestPage "LT PRH NoType C"; What: Text) R: Text
    begin
        case true of
            What = 'first':
                R := Format(P.First());
            What = 'last':
                R := Format(P.Last());
            What = 'next':
                R := Format(P.Next());
            What = 'prev':
                R := Format(P.Previous());
            What = 'pnext':
                R := Format(P.Lines.Next());
            What = 'pprev':
                R := Format(P.Lines.Previous());
            What = 'rval':
                R := P.Lines.HC.Value() + ',' + P.Lines.Descr.Value();
        end;
    end;
}
