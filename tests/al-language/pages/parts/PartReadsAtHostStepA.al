// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpart/testpart-data-type
// Scope: in-scope
// Fixtures used: LT PRX Header/Line/Log/Rows and LT PRX Part A (PartReadsAtHostStepObjects.al), Assert
// local object: one host page per page type, because the page type is under test.
// Measures what a TestPage reads from a subpage part around a host step, for part A, whose triggers log every call:
// which row the part stands on and which triggers ran, step by step. One test per cell.
// The expected text holds one piece per step: |step=result:triggers. A trigger reads
// name(Header.Row<xHeader.xRow); an h prefix is a host trigger; N = OnNewRecord, g = OnAfterGetRecord,
// c = OnAfterGetCurrRecord. The last piece lists the stored headers and the number of stored lines.
// Every expected text is the answer of BC 28.5; other versions are checked by the corpus CI.
// BC versions: 28.5 local; 27 and 29 by the corpus CI.

page 70204 "LT PRX List A"
{
    PageType = List;
    SourceTable = "LT PRX Header";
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
            part(Lines; "LT PRX Part A")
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
        Log: Codeunit "LT PRX Log";
}

codeunit 70205 "LT PRX T List A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PRX Log";

    [Test]
    procedure Edit_s1_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'next;prev;next;next;prev;last;first', 'List host, part A, Edit_s1_1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|next=Yes:hg(H3.0<H2.0) hg(H3.0<H3.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|prev=Yes:hg(H2.0<H3.0) hg(H2.0<H2.0) hc(H2.0<H3.0) g(H2.1<H3.1) g(H2.1<H2.1) c(H2.1<H3.1)' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_s2_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'goto:H2;goto:H2;next;goto:H1;goto:H3;first;first;last;last;prev', 'List host, part A, Edit_s2_1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|goto:H2=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|goto:H2=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1) hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|next=Yes:hg(H3.0<H2.0) hg(H3.0<H3.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|goto:H1=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|goto:H3=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1) hg(H3.0<H2.0) hg(H3.0<H3.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|first=Yes:' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.1<H3.1) c(H3.1<H1.1)' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H3.0)' +
            '|prev=Yes:hg(H2.0<H3.0) hg(H2.0<H2.0) hc(H2.0<H3.0) g(H2.1<H3.1) g(H2.1<H2.1) c(H2.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_s2_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'goto:H2;goto:H2;next;goto:H1;goto:H3;first;first;last;last;prev', 'List host, part A, Edit_s2_3',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|goto:H2=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|goto:H2=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H2.1) hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.3) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.3)' +
            '|next=Yes:hg(H3.0<H2.0) hg(H3.0<H3.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|goto:H1=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H3.1)' +
            '|goto:H3=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.3) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.3) hg(H3.0<H2.0) hg(H3.0<H3.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H3.1)' +
            '|first=Yes:' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H1.0) g(H3.1<H1.3) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H1.3)' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H3.0)' +
            '|prev=Yes:hg(H2.0<H3.0) hg(H2.0<H2.0) hc(H2.0<H3.0) g(H2.3<H3.1) g(H2.2<H2.3) g(H2.1<H2.2) g(H2.3<H2.1) g(H2.3<H2.3) c(H2.3<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_s1_1()
    begin
        Check('H1:1,H2:1,H3:1', true, 'next;prev;next;next;prev;last;first', 'List host, part A, View_s1_1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|next=Yes:hg(H3.0<H2.0) hg(H3.0<H3.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|prev=Yes:hg(H2.0<H3.0) hg(H2.0<H2.0) hc(H2.0<H3.0) g(H2.1<H3.1) g(H2.1<H2.1) c(H2.1<H3.1)' +
            '|last=Yes:hg(H3.0<H2.0) hg(H3.0<H3.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure View_s2_1()
    begin
        Check('H1:1,H2:1,H3:1', true, 'goto:H2;goto:H2;next;goto:H1;goto:H3;first;first;last;last;prev', 'List host, part A, View_s2_1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|goto:H2=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|goto:H2=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1) hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|next=Yes:hg(H3.0<H2.0) hg(H3.0<H3.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|goto:H1=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|goto:H3=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1) hg(H3.0<H2.0) hg(H3.0<H3.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|first=Yes:' +
            '|last=Yes:hg(H3.0<H1.0) hg(H3.0<H3.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.1<H3.1) c(H3.1<H1.1)' +
            '|last=Yes:' +
            '|prev=Yes:hg(H2.0<H3.0) hg(H2.0<H2.0) hc(H2.0<H3.0) g(H2.1<H3.1) g(H2.1<H2.1) c(H2.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure View_s2_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'goto:H2;goto:H2;next;goto:H1;goto:H3;first;first;last;last;prev', 'List host, part A, View_s2_3',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|goto:H2=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|goto:H2=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H2.1) hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.3) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.3)' +
            '|next=Yes:hg(H3.0<H2.0) hg(H3.0<H3.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|goto:H1=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H3.1)' +
            '|goto:H3=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.3) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.3) hg(H3.0<H2.0) hg(H3.0<H3.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H3.1)' +
            '|first=Yes:' +
            '|last=Yes:hg(H3.0<H1.0) hg(H3.0<H3.0) hc(H3.0<H1.0) g(H3.1<H1.3) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H1.3)' +
            '|last=Yes:' +
            '|prev=Yes:hg(H2.0<H3.0) hg(H2.0<H2.0) hc(H2.0<H3.0) g(H2.3<H3.1) g(H2.2<H2.3) g(H2.1<H2.2) g(H2.3<H2.1) g(H2.3<H2.3) c(H2.3<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure Edit_read_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'rval;next;rval;prev;rval;last;rval;first;rval;first;rval', 'List host, part A, Edit_read_1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1)' +
            '|rval=H1,row1:' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.1<H3.1) c(H3.1<H1.1)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_read_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'rval;next;rval;prev;rval;last;rval;first;rval;first;rval', 'List host, part A, Edit_read_3',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H2.1)' +
            '|rval=H1,row3:' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H1.0) g(H3.1<H1.3) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H1.3)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H3.1)' +
            '|rval=H1,row3:' +
            '|first=Yes:' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure Edit_last_first_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'last;first', 'List host, part A, Edit_last_first_1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.1<H3.1) c(H3.1<H1.1)' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_last_prev_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'last;prev', 'List host, part A, Edit_last_prev_1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.1<H3.1) c(H3.1<H1.1)' +
            '|prev=Yes:hg(H2.0<H3.0) hg(H2.0<H2.0) hc(H2.0<H3.0) g(H2.1<H3.1) g(H2.1<H2.1) c(H2.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_goto_prev_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'goto:H3;prev', 'List host, part A, Edit_goto_prev_1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|goto:H3=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1) hg(H3.0<H2.0) hg(H3.0<H3.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|prev=Yes:hg(H2.0<H3.0) hg(H2.0<H2.0) hc(H2.0<H3.0) g(H2.1<H3.1) g(H2.1<H2.1) c(H2.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_goto_first_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'goto:H3;first', 'List host, part A, Edit_goto_first_1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|goto:H3=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1) hg(H3.0<H2.0) hg(H3.0<H3.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_next_first_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'next;first', 'List host, part A, Edit_next_first_1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|first=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_next_prev_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'next;prev', 'List host, part A, Edit_next_prev_1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_chg1()
    begin
        Check('H1:2,H2:2', false, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'List host, part A, Edit_chg1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.1<H2.2) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.2<H2.1) g(H1.1<H1.2) g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H2.1)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure Edit_chg2()
    begin
        Check('H1:2,H2:2', false, 'rval;chg:2;first;pnext;rval', 'List host, part A, Edit_chg2',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|chg:2=:' +
            '|first=Yes:' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,new2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure Edit_del1()
    begin
        Check('H1:2,H2:2', false, 'rval;del:1;first;rval;pnext;rval', 'List host, part A, Edit_del1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|del:1=:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/3');
    end;

    [Test]
    procedure Edit_ins()
    begin
        Check('H1:2,H2:2', false, 'rval;ins;first;rval;pfirst;rval', 'List host, part A, Edit_ins',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|ins=:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|pfirst=Yes:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/5');
    end;

    [Test]
    procedure Edit_last1()
    begin
        Check('H1:2', false, 'rval;chg:1;last;rval;last;rval', 'List host, part A, Edit_last1',
            '|open:hg(H1.0<.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|last=Yes:hN(.0<H1.0) hc(.0<.0) hg(H1.0<.0) hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|last=Yes:hN(.0<H1.0) hc(.0<.0) hN(.0<H1.0) hc(.0<.0) hg(H1.0<.0) hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm]/2');
    end;

    [Test]
    procedure View_chg1()
    begin
        Check('H1:2,H2:2', true, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'List host, part A, View_chg1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.1<H2.2) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.2<H2.1) g(H1.1<H1.2) g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H2.1)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure View_chg2()
    begin
        Check('H1:2,H2:2', true, 'rval;chg:2;first;pnext;rval', 'List host, part A, View_chg2',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|chg:2=:' +
            '|first=Yes:' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,new2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure View_del1()
    begin
        Check('H1:2,H2:2', true, 'rval;del:1;first;rval;pnext;rval', 'List host, part A, View_del1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|del:1=:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/3');
    end;

    [Test]
    procedure View_ins()
    begin
        Check('H1:2,H2:2', true, 'rval;ins;first;rval;pfirst;rval', 'List host, part A, View_ins',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|ins=:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|pfirst=Yes:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/5');
    end;

    [Test]
    procedure View_last1()
    begin
        Check('H1:2', true, 'rval;chg:1;last;rval;last;rval', 'List host, part A, View_last1',
            '|open:hg(H1.0<.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|last=Yes:' +
            '|rval=H1,row1:' +
            '|last=Yes:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm]/2');
    end;

    [Test]
    procedure Edit_mv_pnext()
    begin
        Check('H1:3,H2:3', false, 'pnext;rval;first;rval;first;rval', 'List host, part A, Edit_mv_pnext',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pfirst()
    begin
        Check('H1:3,H2:3', false, 'pfirst;rval;first;rval;first;rval', 'List host, part A, Edit_mv_pfirst',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pfirst=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_plast()
    begin
        Check('H1:3,H2:3', false, 'plast;rval;first;rval;first;rval', 'List host, part A, Edit_mv_plast',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:N(H1.0<H1.3) n c(H1.0<H1.0) g(H1.3<H1.0) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|rval=H1,row3:' +
            '|first=Yes:' +
            '|rval=H1,row3:' +
            '|first=Yes:' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pprev()
    begin
        Check('H1:3,H2:3', false, 'pprev;rval;first;rval;first;rval', 'List host, part A, Edit_mv_pprev',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pprev=No:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pgoto()
    begin
        Check('H1:3,H2:3', false, 'pgoto:2;rval;first;rval;first;rval', 'List host, part A, Edit_mv_pgoto',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgoto:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pgorec()
    begin
        Check('H1:3,H2:3', false, 'pgorec:2;rval;first;rval;first;rval', 'List host, part A, Edit_mv_pgorec',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgorec:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_plprev()
    begin
        Check('H1:3,H2:3', false, 'plast;pprev;rval;first;rval;first;rval', 'List host, part A, Edit_mv_plprev',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:N(H1.0<H1.3) n c(H1.0<H1.0) g(H1.3<H1.0) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|pprev=Yes:g(H1.2<H1.3) g(H1.2<H1.2) c(H1.2<H1.3)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pnext()
    begin
        Check('H1:3,H2:3', true, 'pnext;rval;first;rval;first;rval', 'List host, part A, View_mv_pnext',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pfirst()
    begin
        Check('H1:3,H2:3', true, 'pfirst;rval;first;rval;first;rval', 'List host, part A, View_mv_pfirst',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pfirst=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_plast()
    begin
        Check('H1:3,H2:3', true, 'plast;rval;first;rval;first;rval', 'List host, part A, View_mv_plast',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|rval=H1,row3:' +
            '|first=Yes:' +
            '|rval=H1,row3:' +
            '|first=Yes:' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pprev()
    begin
        Check('H1:3,H2:3', true, 'pprev;rval;first;rval;first;rval', 'List host, part A, View_mv_pprev',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pprev=No:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pgoto()
    begin
        Check('H1:3,H2:3', true, 'pgoto:2;rval;first;rval;first;rval', 'List host, part A, View_mv_pgoto',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgoto:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pgorec()
    begin
        Check('H1:3,H2:3', true, 'pgorec:2;rval;first;rval;first;rval', 'List host, part A, View_mv_pgorec',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgorec:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_plprev()
    begin
        Check('H1:3,H2:3', true, 'plast;pprev;rval;first;rval;first;rval', 'List host, part A, View_mv_plprev',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|pprev=Yes:g(H1.2<H1.3) g(H1.2<H1.2) c(H1.2<H1.3)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mix_nnp()
    begin
        Check('H1:3,H2:3', false, 'pnext;pnext;pprev;rval;first;rval;first;rval', 'List host, part A, Edit_mix_nnp',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|pnext=Yes:g(H1.3<H1.2) g(H1.3<H1.3) c(H1.3<H1.2)' +
            '|pprev=Yes:g(H1.2<H1.3) g(H1.2<H1.2) c(H1.2<H1.3)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mix_nf()
    begin
        Check('H1:3,H2:3', false, 'pnext;pfirst;rval;first;rval;first;rval', 'List host, part A, Edit_mix_nf',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|pfirst=Yes:g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.2)' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mix_nl()
    begin
        Check('H1:3,H2:3', false, 'pnext;plast;rval;first;rval;first;rval', 'List host, part A, Edit_mix_nl',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|plast=Yes:N(H1.0<H1.3) n c(H1.0<H1.0) g(H1.3<H1.0) g(H1.3<H1.3) c(H1.3<H1.2)' +
            '|rval=H1,row3:' +
            '|first=Yes:' +
            '|rval=H1,row3:' +
            '|first=Yes:' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mix_fn()
    begin
        Check('H1:3,H2:3', false, 'pfirst;pnext;rval;first;rval;first;rval', 'List host, part A, Edit_mix_fn',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pfirst=Yes:' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mix_nnp()
    begin
        Check('H1:3,H2:3', true, 'pnext;pnext;pprev;rval;first;rval;first;rval', 'List host, part A, View_mix_nnp',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|pnext=Yes:g(H1.3<H1.2) g(H1.3<H1.3) c(H1.3<H1.2)' +
            '|pprev=Yes:g(H1.2<H1.3) g(H1.2<H1.2) c(H1.2<H1.3)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mix_nf()
    begin
        Check('H1:3,H2:3', true, 'pnext;pfirst;rval;first;rval;first;rval', 'List host, part A, View_mix_nf',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|pfirst=Yes:g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.2)' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mix_nl()
    begin
        Check('H1:3,H2:3', true, 'pnext;plast;rval;first;rval;first;rval', 'List host, part A, View_mix_nl',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|plast=Yes:g(H1.3<H1.2) g(H1.3<H1.3) c(H1.3<H1.2)' +
            '|rval=H1,row3:' +
            '|first=Yes:' +
            '|rval=H1,row3:' +
            '|first=Yes:' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mix_fn()
    begin
        Check('H1:3,H2:3', true, 'pfirst;pnext;rval;first;rval;first;rval', 'List host, part A, View_mix_fn',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pfirst=Yes:' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    local procedure Check(Hosts: Text; ViewMode: Boolean; Steps: Text; Cell: Text; Expected: Text)
    var
        Rows: Codeunit "LT PRX Rows";
        P: TestPage "LT PRX List A";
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

    local procedure Act(var P: TestPage "LT PRX List A"; What: Text) R: Text
    var
        Line: Record "LT PRX Line";
        Rows: Codeunit "LT PRX Rows";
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
            What = 'pfirst':
                R := Format(P.Lines.First());
            What = 'pnext':
                R := Format(P.Lines.Next());
            What = 'plast':
                R := Format(P.Lines.Last());
            What = 'pprev':
                R := Format(P.Lines.Previous());
            What = 'rval':
                R := P.Lines.HC.Value() + ',' + P.Lines.Descr.Value();
            What = 'ins':
                Rows.AddLine('H1', 5000, 'ins');
            What.StartsWith('goto:'):
                R := Format(P.GoToKey(CopyStr(What, 6)));
            What.StartsWith('pgoto:'):
                R := Format(P.Lines.GoToKey('H1', 20000));
            What.StartsWith('chg:'):
                Rows.ModifyLine(RowNo(CopyStr(What, 5)));
            What.StartsWith('del:'):
                Rows.DeleteLine(RowNo(CopyStr(What, 5)));
            What.StartsWith('pgorec:'):
                begin
                    Line.Get('H1', 20000);
                    R := Format(P.Lines.GoToRecord(Line));
                end;
        end;
    end;

    local procedure RowNo(T: Text) Result: Integer
    begin
        Evaluate(Result, T);
    end;
}

page 70206 "LT PRX Card A"
{
    PageType = Card;
    SourceTable = "LT PRX Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            part(Lines; "LT PRX Part A")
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
        Log: Codeunit "LT PRX Log";
}

codeunit 70206 "LT PRX T Card A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PRX Log";

    [Test]
    procedure Edit_s1_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'next;prev;next;next;prev;last;first', 'Card host, part A, Edit_s1_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|next=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|prev=Yes:hg(H2.0<H3.0) hc(H2.0<H3.0) g(H2.1<H3.1) g(H2.1<H2.1) c(H2.1<H3.1)' +
            '|last=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_s2_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'goto:H2;goto:H2;next;goto:H1;goto:H3;first;first;last;last;prev', 'Card host, part A, Edit_s2_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|goto:H2=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|goto:H2=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|next=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|goto:H1=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|goto:H3=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1) hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.1<H3.1) c(H3.1<H1.1)' +
            '|last=No:' +
            '|prev=Yes:hg(H2.0<H3.0) hc(H2.0<H3.0) g(H2.1<H3.1) g(H2.1<H2.1) c(H2.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_s2_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'goto:H2;goto:H2;next;goto:H1;goto:H3;first;first;last;last;prev', 'Card host, part A, Edit_s2_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|goto:H2=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|goto:H2=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H2.1) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.3) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.3)' +
            '|next=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|goto:H1=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H3.1)' +
            '|goto:H3=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.3) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.3) hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H3.1)' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.3) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H1.3)' +
            '|last=No:' +
            '|prev=Yes:hg(H2.0<H3.0) hc(H2.0<H3.0) g(H2.3<H3.1) g(H2.2<H2.3) g(H2.1<H2.2) g(H2.3<H2.1) g(H2.3<H2.3) c(H2.3<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_s1_1()
    begin
        Check('H1:1,H2:1,H3:1', true, 'next;prev;next;next;prev;last;first', 'Card host, part A, View_s1_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|next=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|prev=Yes:hg(H2.0<H3.0) hc(H2.0<H3.0) g(H2.1<H3.1) g(H2.1<H2.1) c(H2.1<H3.1)' +
            '|last=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure View_s2_1()
    begin
        Check('H1:1,H2:1,H3:1', true, 'goto:H2;goto:H2;next;goto:H1;goto:H3;first;first;last;last;prev', 'Card host, part A, View_s2_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|goto:H2=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|goto:H2=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|next=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|goto:H1=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|goto:H3=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1) hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.1<H3.1) c(H3.1<H1.1)' +
            '|last=No:' +
            '|prev=Yes:hg(H2.0<H3.0) hc(H2.0<H3.0) g(H2.1<H3.1) g(H2.1<H2.1) c(H2.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure View_s2_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'goto:H2;goto:H2;next;goto:H1;goto:H3;first;first;last;last;prev', 'Card host, part A, View_s2_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|goto:H2=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|goto:H2=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H2.1) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.3) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.3)' +
            '|next=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|goto:H1=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H3.1)' +
            '|goto:H3=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.3) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.3) hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H3.1)' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.3) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H1.3)' +
            '|last=No:' +
            '|prev=Yes:hg(H2.0<H3.0) hc(H2.0<H3.0) g(H2.3<H3.1) g(H2.2<H2.3) g(H2.1<H2.2) g(H2.3<H2.1) g(H2.3<H2.3) c(H2.3<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure Edit_read_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'rval;next;rval;prev;rval;last;rval;first;rval;first;rval', 'Card host, part A, Edit_read_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1)' +
            '|rval=H1,row1:' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.1<H3.1) c(H3.1<H1.1)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_read_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'rval;next;rval;prev;rval;last;rval;first;rval;first;rval', 'Card host, part A, Edit_read_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H2.1)' +
            '|rval=H1,row3:' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.3) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H1.3)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H3.1)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure Edit_last_first_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'last;first', 'Card host, part A, Edit_last_first_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.1<H3.1) c(H3.1<H1.1)' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_last_prev_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'last;prev', 'Card host, part A, Edit_last_prev_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.1<H3.1) c(H3.1<H1.1)' +
            '|prev=Yes:hg(H2.0<H3.0) hc(H2.0<H3.0) g(H2.1<H3.1) g(H2.1<H2.1) c(H2.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_chg1()
    begin
        Check('H1:2,H2:2', false, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'Card host, part A, Edit_chg1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.1<H2.2) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.2<H2.1) g(H1.1<H1.2) g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H2.1)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure Edit_chg2()
    begin
        Check('H1:2,H2:2', false, 'rval;chg:2;first;pnext;rval', 'Card host, part A, Edit_chg2',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|chg:2=:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,new2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure Edit_del1()
    begin
        Check('H1:2,H2:2', false, 'rval;del:1;first;rval;pnext;rval', 'Card host, part A, Edit_del1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|del:1=:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/3');
    end;

    [Test]
    procedure Edit_ins()
    begin
        Check('H1:2,H2:2', false, 'rval;ins;first;rval;pfirst;rval', 'Card host, part A, Edit_ins',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|ins=:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|pfirst=Yes:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/5');
    end;

    [Test]
    procedure Edit_last1()
    begin
        Check('H1:2', false, 'rval;chg:1;last;rval;last;rval', 'Card host, part A, Edit_last1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|last=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|last=No:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm]/2');
    end;

    [Test]
    procedure View_chg1()
    begin
        Check('H1:2,H2:2', true, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'Card host, part A, View_chg1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.1<H2.2) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.2<H2.1) g(H1.1<H1.2) g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H2.1)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure View_chg2()
    begin
        Check('H1:2,H2:2', true, 'rval;chg:2;first;pnext;rval', 'Card host, part A, View_chg2',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|chg:2=:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,new2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure View_del1()
    begin
        Check('H1:2,H2:2', true, 'rval;del:1;first;rval;pnext;rval', 'Card host, part A, View_del1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|del:1=:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/3');
    end;

    [Test]
    procedure View_ins()
    begin
        Check('H1:2,H2:2', true, 'rval;ins;first;rval;pfirst;rval', 'Card host, part A, View_ins',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|ins=:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|pfirst=Yes:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/5');
    end;

    [Test]
    procedure View_last1()
    begin
        Check('H1:2', true, 'rval;chg:1;last;rval;last;rval', 'Card host, part A, View_last1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|last=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|last=No:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm]/2');
    end;

    [Test]
    procedure Edit_mv_pnext()
    begin
        Check('H1:3,H2:3', false, 'pnext;rval;first;rval;first;rval', 'Card host, part A, Edit_mv_pnext',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pfirst()
    begin
        Check('H1:3,H2:3', false, 'pfirst;rval;first;rval;first;rval', 'Card host, part A, Edit_mv_pfirst',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pfirst=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_plast()
    begin
        Check('H1:3,H2:3', false, 'plast;rval;first;rval;first;rval', 'Card host, part A, Edit_mv_plast',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:N(H1.0<H1.3) n c(H1.0<H1.0) g(H1.3<H1.0) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pprev()
    begin
        Check('H1:3,H2:3', false, 'pprev;rval;first;rval;first;rval', 'Card host, part A, Edit_mv_pprev',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pprev=No:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pgoto()
    begin
        Check('H1:3,H2:3', false, 'pgoto:2;rval;first;rval;first;rval', 'Card host, part A, Edit_mv_pgoto',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgoto:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pgorec()
    begin
        Check('H1:3,H2:3', false, 'pgorec:2;rval;first;rval;first;rval', 'Card host, part A, Edit_mv_pgorec',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgorec:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_plprev()
    begin
        Check('H1:3,H2:3', false, 'plast;pprev;rval;first;rval;first;rval', 'Card host, part A, Edit_mv_plprev',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:N(H1.0<H1.3) n c(H1.0<H1.0) g(H1.3<H1.0) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|pprev=Yes:g(H1.2<H1.3) g(H1.2<H1.2) c(H1.2<H1.3)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pnext()
    begin
        Check('H1:3,H2:3', true, 'pnext;rval;first;rval;first;rval', 'Card host, part A, View_mv_pnext',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pfirst()
    begin
        Check('H1:3,H2:3', true, 'pfirst;rval;first;rval;first;rval', 'Card host, part A, View_mv_pfirst',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pfirst=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_plast()
    begin
        Check('H1:3,H2:3', true, 'plast;rval;first;rval;first;rval', 'Card host, part A, View_mv_plast',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pprev()
    begin
        Check('H1:3,H2:3', true, 'pprev;rval;first;rval;first;rval', 'Card host, part A, View_mv_pprev',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pprev=No:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pgoto()
    begin
        Check('H1:3,H2:3', true, 'pgoto:2;rval;first;rval;first;rval', 'Card host, part A, View_mv_pgoto',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgoto:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pgorec()
    begin
        Check('H1:3,H2:3', true, 'pgorec:2;rval;first;rval;first;rval', 'Card host, part A, View_mv_pgorec',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgorec:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_plprev()
    begin
        Check('H1:3,H2:3', true, 'plast;pprev;rval;first;rval;first;rval', 'Card host, part A, View_mv_plprev',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|pprev=Yes:g(H1.2<H1.3) g(H1.2<H1.2) c(H1.2<H1.3)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mix_nnp()
    begin
        Check('H1:3,H2:3', false, 'pnext;pnext;pprev;rval;first;rval;first;rval', 'Card host, part A, Edit_mix_nnp',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|pnext=Yes:g(H1.3<H1.2) g(H1.3<H1.3) c(H1.3<H1.2)' +
            '|pprev=Yes:g(H1.2<H1.3) g(H1.2<H1.2) c(H1.2<H1.3)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mix_nf()
    begin
        Check('H1:3,H2:3', false, 'pnext;pfirst;rval;first;rval;first;rval', 'Card host, part A, Edit_mix_nf',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|pfirst=Yes:g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.2)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mix_nl()
    begin
        Check('H1:3,H2:3', false, 'pnext;plast;rval;first;rval;first;rval', 'Card host, part A, Edit_mix_nl',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|plast=Yes:N(H1.0<H1.3) n c(H1.0<H1.0) g(H1.3<H1.0) g(H1.3<H1.3) c(H1.3<H1.2)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mix_fn()
    begin
        Check('H1:3,H2:3', false, 'pfirst;pnext;rval;first;rval;first;rval', 'Card host, part A, Edit_mix_fn',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pfirst=Yes:' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mix_nnp()
    begin
        Check('H1:3,H2:3', true, 'pnext;pnext;pprev;rval;first;rval;first;rval', 'Card host, part A, View_mix_nnp',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|pnext=Yes:g(H1.3<H1.2) g(H1.3<H1.3) c(H1.3<H1.2)' +
            '|pprev=Yes:g(H1.2<H1.3) g(H1.2<H1.2) c(H1.2<H1.3)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mix_nf()
    begin
        Check('H1:3,H2:3', true, 'pnext;pfirst;rval;first;rval;first;rval', 'Card host, part A, View_mix_nf',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|pfirst=Yes:g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.2)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mix_nl()
    begin
        Check('H1:3,H2:3', true, 'pnext;plast;rval;first;rval;first;rval', 'Card host, part A, View_mix_nl',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|plast=Yes:g(H1.3<H1.2) g(H1.3<H1.3) c(H1.3<H1.2)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mix_fn()
    begin
        Check('H1:3,H2:3', true, 'pfirst;pnext;rval;first;rval;first;rval', 'Card host, part A, View_mix_fn',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pfirst=Yes:' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    local procedure Check(Hosts: Text; ViewMode: Boolean; Steps: Text; Cell: Text; Expected: Text)
    var
        Rows: Codeunit "LT PRX Rows";
        P: TestPage "LT PRX Card A";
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

    local procedure Act(var P: TestPage "LT PRX Card A"; What: Text) R: Text
    var
        Line: Record "LT PRX Line";
        Rows: Codeunit "LT PRX Rows";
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
            What = 'pfirst':
                R := Format(P.Lines.First());
            What = 'pnext':
                R := Format(P.Lines.Next());
            What = 'plast':
                R := Format(P.Lines.Last());
            What = 'pprev':
                R := Format(P.Lines.Previous());
            What = 'rval':
                R := P.Lines.HC.Value() + ',' + P.Lines.Descr.Value();
            What = 'ins':
                Rows.AddLine('H1', 5000, 'ins');
            What.StartsWith('goto:'):
                R := Format(P.GoToKey(CopyStr(What, 6)));
            What.StartsWith('pgoto:'):
                R := Format(P.Lines.GoToKey('H1', 20000));
            What.StartsWith('chg:'):
                Rows.ModifyLine(RowNo(CopyStr(What, 5)));
            What.StartsWith('del:'):
                Rows.DeleteLine(RowNo(CopyStr(What, 5)));
            What.StartsWith('pgorec:'):
                begin
                    Line.Get('H1', 20000);
                    R := Format(P.Lines.GoToRecord(Line));
                end;
        end;
    end;

    local procedure RowNo(T: Text) Result: Integer
    begin
        Evaluate(Result, T);
    end;
}

page 70207 "LT PRX Doc A"
{
    PageType = Document;
    SourceTable = "LT PRX Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            part(Lines; "LT PRX Part A")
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
        Log: Codeunit "LT PRX Log";
}

codeunit 70207 "LT PRX T Doc A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PRX Log";

    [Test]
    procedure Edit_s1_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'next;prev;next;next;prev;last;first', 'Doc host, part A, Edit_s1_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|next=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|prev=Yes:hg(H2.0<H3.0) hc(H2.0<H3.0) g(H2.1<H3.1) g(H2.1<H2.1) c(H2.1<H3.1)' +
            '|last=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_s2_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'goto:H2;goto:H2;next;goto:H1;goto:H3;first;first;last;last;prev', 'Doc host, part A, Edit_s2_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|goto:H2=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|goto:H2=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|next=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|goto:H1=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|goto:H3=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1) hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.1<H3.1) c(H3.1<H1.1)' +
            '|last=No:' +
            '|prev=Yes:hg(H2.0<H3.0) hc(H2.0<H3.0) g(H2.1<H3.1) g(H2.1<H2.1) c(H2.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_s2_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'goto:H2;goto:H2;next;goto:H1;goto:H3;first;first;last;last;prev', 'Doc host, part A, Edit_s2_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|goto:H2=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|goto:H2=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H2.1) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.3) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.3)' +
            '|next=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|goto:H1=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H3.1)' +
            '|goto:H3=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.3) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.3) hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H3.1)' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.3) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H1.3)' +
            '|last=No:' +
            '|prev=Yes:hg(H2.0<H3.0) hc(H2.0<H3.0) g(H2.3<H3.1) g(H2.2<H2.3) g(H2.1<H2.2) g(H2.3<H2.1) g(H2.3<H2.3) c(H2.3<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_s1_1()
    begin
        Check('H1:1,H2:1,H3:1', true, 'next;prev;next;next;prev;last;first', 'Doc host, part A, View_s1_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|next=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|prev=Yes:hg(H2.0<H3.0) hc(H2.0<H3.0) g(H2.1<H3.1) g(H2.1<H2.1) c(H2.1<H3.1)' +
            '|last=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure View_s2_1()
    begin
        Check('H1:1,H2:1,H3:1', true, 'goto:H2;goto:H2;next;goto:H1;goto:H3;first;first;last;last;prev', 'Doc host, part A, View_s2_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|goto:H2=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|goto:H2=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|next=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|goto:H1=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|goto:H3=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1) hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.1<H3.1) c(H3.1<H1.1)' +
            '|last=No:' +
            '|prev=Yes:hg(H2.0<H3.0) hc(H2.0<H3.0) g(H2.1<H3.1) g(H2.1<H2.1) c(H2.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure View_s2_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'goto:H2;goto:H2;next;goto:H1;goto:H3;first;first;last;last;prev', 'Doc host, part A, View_s2_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|goto:H2=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|goto:H2=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H2.1) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.3) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.3)' +
            '|next=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|goto:H1=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H3.1)' +
            '|goto:H3=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.3) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.3) hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H3.1)' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.3) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H1.3)' +
            '|last=No:' +
            '|prev=Yes:hg(H2.0<H3.0) hc(H2.0<H3.0) g(H2.3<H3.1) g(H2.2<H2.3) g(H2.1<H2.2) g(H2.3<H2.1) g(H2.3<H2.3) c(H2.3<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure Edit_chg1()
    begin
        Check('H1:2,H2:2', false, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'Doc host, part A, Edit_chg1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.1<H2.2) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.2<H2.1) g(H1.1<H1.2) g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H2.1)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure View_chg1()
    begin
        Check('H1:2,H2:2', true, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'Doc host, part A, View_chg1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.1<H2.2) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.2<H2.1) g(H1.1<H1.2) g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H2.1)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure Edit_mv_pnext()
    begin
        Check('H1:3,H2:3', false, 'pnext;rval;first;rval;first;rval', 'Doc host, part A, Edit_mv_pnext',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pfirst()
    begin
        Check('H1:3,H2:3', false, 'pfirst;rval;first;rval;first;rval', 'Doc host, part A, Edit_mv_pfirst',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pfirst=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_plast()
    begin
        Check('H1:3,H2:3', false, 'plast;rval;first;rval;first;rval', 'Doc host, part A, Edit_mv_plast',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:N(H1.0<H1.3) n c(H1.0<H1.0) g(H1.3<H1.0) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pprev()
    begin
        Check('H1:3,H2:3', false, 'pprev;rval;first;rval;first;rval', 'Doc host, part A, Edit_mv_pprev',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pprev=No:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pgoto()
    begin
        Check('H1:3,H2:3', false, 'pgoto:2;rval;first;rval;first;rval', 'Doc host, part A, Edit_mv_pgoto',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgoto:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pgorec()
    begin
        Check('H1:3,H2:3', false, 'pgorec:2;rval;first;rval;first;rval', 'Doc host, part A, Edit_mv_pgorec',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgorec:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_plprev()
    begin
        Check('H1:3,H2:3', false, 'plast;pprev;rval;first;rval;first;rval', 'Doc host, part A, Edit_mv_plprev',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:N(H1.0<H1.3) n c(H1.0<H1.0) g(H1.3<H1.0) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|pprev=Yes:g(H1.2<H1.3) g(H1.2<H1.2) c(H1.2<H1.3)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pnext()
    begin
        Check('H1:3,H2:3', true, 'pnext;rval;first;rval;first;rval', 'Doc host, part A, View_mv_pnext',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pfirst()
    begin
        Check('H1:3,H2:3', true, 'pfirst;rval;first;rval;first;rval', 'Doc host, part A, View_mv_pfirst',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pfirst=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_plast()
    begin
        Check('H1:3,H2:3', true, 'plast;rval;first;rval;first;rval', 'Doc host, part A, View_mv_plast',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pprev()
    begin
        Check('H1:3,H2:3', true, 'pprev;rval;first;rval;first;rval', 'Doc host, part A, View_mv_pprev',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pprev=No:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pgoto()
    begin
        Check('H1:3,H2:3', true, 'pgoto:2;rval;first;rval;first;rval', 'Doc host, part A, View_mv_pgoto',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgoto:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pgorec()
    begin
        Check('H1:3,H2:3', true, 'pgorec:2;rval;first;rval;first;rval', 'Doc host, part A, View_mv_pgorec',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgorec:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_plprev()
    begin
        Check('H1:3,H2:3', true, 'plast;pprev;rval;first;rval;first;rval', 'Doc host, part A, View_mv_plprev',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|pprev=Yes:g(H1.2<H1.3) g(H1.2<H1.2) c(H1.2<H1.3)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    local procedure Check(Hosts: Text; ViewMode: Boolean; Steps: Text; Cell: Text; Expected: Text)
    var
        Rows: Codeunit "LT PRX Rows";
        P: TestPage "LT PRX Doc A";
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

    local procedure Act(var P: TestPage "LT PRX Doc A"; What: Text) R: Text
    var
        Line: Record "LT PRX Line";
        Rows: Codeunit "LT PRX Rows";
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
            What = 'pfirst':
                R := Format(P.Lines.First());
            What = 'pnext':
                R := Format(P.Lines.Next());
            What = 'plast':
                R := Format(P.Lines.Last());
            What = 'pprev':
                R := Format(P.Lines.Previous());
            What = 'rval':
                R := P.Lines.HC.Value() + ',' + P.Lines.Descr.Value();
            What.StartsWith('goto:'):
                R := Format(P.GoToKey(CopyStr(What, 6)));
            What.StartsWith('pgoto:'):
                R := Format(P.Lines.GoToKey('H1', 20000));
            What.StartsWith('chg:'):
                Rows.ModifyLine(RowNo(CopyStr(What, 5)));
            What.StartsWith('pgorec:'):
                begin
                    Line.Get('H1', 20000);
                    R := Format(P.Lines.GoToRecord(Line));
                end;
        end;
    end;

    local procedure RowNo(T: Text) Result: Integer
    begin
        Evaluate(Result, T);
    end;
}

page 70208 "LT PRX Wksh A"
{
    PageType = Worksheet;
    SourceTable = "LT PRX Header";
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
            part(Lines; "LT PRX Part A")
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
        Log: Codeunit "LT PRX Log";
}

codeunit 70208 "LT PRX T Wksh A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PRX Log";

    [Test]
    procedure Edit_s1_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'next;prev;next;next;prev;last;first', 'Wksh host, part A, Edit_s1_1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|next=Yes:hg(H3.0<H2.0) hg(H3.0<H3.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|prev=Yes:hg(H2.0<H3.0) hg(H2.0<H2.0) hc(H2.0<H3.0) g(H2.1<H3.1) g(H2.1<H2.1) c(H2.1<H3.1)' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_s2_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'goto:H2;goto:H2;next;goto:H1;goto:H3;first;first;last;last;prev', 'Wksh host, part A, Edit_s2_1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|goto:H2=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|goto:H2=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1) hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|next=Yes:hg(H3.0<H2.0) hg(H3.0<H3.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|goto:H1=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|goto:H3=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1) hg(H3.0<H2.0) hg(H3.0<H3.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|first=Yes:' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.1<H3.1) c(H3.1<H1.1)' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H3.0)' +
            '|prev=Yes:hg(H2.0<H3.0) hg(H2.0<H2.0) hc(H2.0<H3.0) g(H2.1<H3.1) g(H2.1<H2.1) c(H2.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_s2_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'goto:H2;goto:H2;next;goto:H1;goto:H3;first;first;last;last;prev', 'Wksh host, part A, Edit_s2_3',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|goto:H2=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|goto:H2=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H2.1) hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.3) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.3)' +
            '|next=Yes:hg(H3.0<H2.0) hg(H3.0<H3.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|goto:H1=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H3.1)' +
            '|goto:H3=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.3) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.3) hg(H3.0<H2.0) hg(H3.0<H3.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H3.1)' +
            '|first=Yes:' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H1.0) g(H3.1<H1.3) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H1.3)' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H3.0)' +
            '|prev=Yes:hg(H2.0<H3.0) hg(H2.0<H2.0) hc(H2.0<H3.0) g(H2.3<H3.1) g(H2.2<H2.3) g(H2.1<H2.2) g(H2.3<H2.1) g(H2.3<H2.3) c(H2.3<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure Edit_chg1()
    begin
        Check('H1:2,H2:2', false, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'Wksh host, part A, Edit_chg1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.1<H2.2) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.2<H2.1) g(H1.1<H1.2) g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H2.1)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure View_chg1()
    begin
        Check('H1:2,H2:2', true, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'Wksh host, part A, View_chg1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.1<H2.2) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0) g(H1.2<H2.1) g(H1.1<H1.2) g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H2.1)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure Edit_mv_pnext()
    begin
        Check('H1:3,H2:3', false, 'pnext;rval;first;rval;first;rval', 'Wksh host, part A, Edit_mv_pnext',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pfirst()
    begin
        Check('H1:3,H2:3', false, 'pfirst;rval;first;rval;first;rval', 'Wksh host, part A, Edit_mv_pfirst',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pfirst=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_plast()
    begin
        Check('H1:3,H2:3', false, 'plast;rval;first;rval;first;rval', 'Wksh host, part A, Edit_mv_plast',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:N(H1.0<H1.3) n c(H1.0<H1.0) g(H1.3<H1.0) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|rval=H1,row3:' +
            '|first=Yes:' +
            '|rval=H1,row3:' +
            '|first=Yes:' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pprev()
    begin
        Check('H1:3,H2:3', false, 'pprev;rval;first;rval;first;rval', 'Wksh host, part A, Edit_mv_pprev',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pprev=No:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pgoto()
    begin
        Check('H1:3,H2:3', false, 'pgoto:2;rval;first;rval;first;rval', 'Wksh host, part A, Edit_mv_pgoto',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgoto:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pgorec()
    begin
        Check('H1:3,H2:3', false, 'pgorec:2;rval;first;rval;first;rval', 'Wksh host, part A, Edit_mv_pgorec',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgorec:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_plprev()
    begin
        Check('H1:3,H2:3', false, 'plast;pprev;rval;first;rval;first;rval', 'Wksh host, part A, Edit_mv_plprev',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:N(H1.0<H1.3) n c(H1.0<H1.0) g(H1.3<H1.0) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|pprev=Yes:g(H1.2<H1.3) g(H1.2<H1.2) c(H1.2<H1.3)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pnext()
    begin
        Check('H1:3,H2:3', true, 'pnext;rval;first;rval;first;rval', 'Wksh host, part A, View_mv_pnext',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pfirst()
    begin
        Check('H1:3,H2:3', true, 'pfirst;rval;first;rval;first;rval', 'Wksh host, part A, View_mv_pfirst',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pfirst=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_plast()
    begin
        Check('H1:3,H2:3', true, 'plast;rval;first;rval;first;rval', 'Wksh host, part A, View_mv_plast',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:N(H1.0<H1.3) n c(H1.0<H1.0) g(H1.3<H1.0) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|rval=H1,row3:' +
            '|first=Yes:' +
            '|rval=H1,row3:' +
            '|first=Yes:' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pprev()
    begin
        Check('H1:3,H2:3', true, 'pprev;rval;first;rval;first;rval', 'Wksh host, part A, View_mv_pprev',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pprev=No:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pgoto()
    begin
        Check('H1:3,H2:3', true, 'pgoto:2;rval;first;rval;first;rval', 'Wksh host, part A, View_mv_pgoto',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgoto:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pgorec()
    begin
        Check('H1:3,H2:3', true, 'pgorec:2;rval;first;rval;first;rval', 'Wksh host, part A, View_mv_pgorec',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgorec:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_plprev()
    begin
        Check('H1:3,H2:3', true, 'plast;pprev;rval;first;rval;first;rval', 'Wksh host, part A, View_mv_plprev',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:N(H1.0<H1.3) n c(H1.0<H1.0) g(H1.3<H1.0) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|pprev=Yes:g(H1.2<H1.3) g(H1.2<H1.2) c(H1.2<H1.3)' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    local procedure Check(Hosts: Text; ViewMode: Boolean; Steps: Text; Cell: Text; Expected: Text)
    var
        Rows: Codeunit "LT PRX Rows";
        P: TestPage "LT PRX Wksh A";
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

    local procedure Act(var P: TestPage "LT PRX Wksh A"; What: Text) R: Text
    var
        Line: Record "LT PRX Line";
        Rows: Codeunit "LT PRX Rows";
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
            What = 'pfirst':
                R := Format(P.Lines.First());
            What = 'pnext':
                R := Format(P.Lines.Next());
            What = 'plast':
                R := Format(P.Lines.Last());
            What = 'pprev':
                R := Format(P.Lines.Previous());
            What = 'rval':
                R := P.Lines.HC.Value() + ',' + P.Lines.Descr.Value();
            What.StartsWith('goto:'):
                R := Format(P.GoToKey(CopyStr(What, 6)));
            What.StartsWith('pgoto:'):
                R := Format(P.Lines.GoToKey('H1', 20000));
            What.StartsWith('chg:'):
                Rows.ModifyLine(RowNo(CopyStr(What, 5)));
            What.StartsWith('pgorec:'):
                begin
                    Line.Get('H1', 20000);
                    R := Format(P.Lines.GoToRecord(Line));
                end;
        end;
    end;

    local procedure RowNo(T: Text) Result: Integer
    begin
        Evaluate(Result, T);
    end;
}

page 70209 "LT PRX ListPlus A"
{
    PageType = ListPlus;
    SourceTable = "LT PRX Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            part(Lines; "LT PRX Part A")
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
        Log: Codeunit "LT PRX Log";
}

codeunit 70210 "LT PRX T ListPlus A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PRX Log";

    [Test]
    procedure Edit_s1_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'next;prev;next;next;prev;last;first', 'ListPlus host, part A, Edit_s1_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|next=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|prev=Yes:hg(H2.0<H3.0) hc(H2.0<H3.0) g(H2.1<H3.1) g(H2.1<H2.1) c(H2.1<H3.1)' +
            '|last=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_s2_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'goto:H2;goto:H2;next;goto:H1;goto:H3;first;first;last;last;prev', 'ListPlus host, part A, Edit_s2_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|goto:H2=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|goto:H2=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|next=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|goto:H1=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|goto:H3=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1) hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.1<H3.1) c(H3.1<H1.1)' +
            '|last=No:' +
            '|prev=Yes:hg(H2.0<H3.0) hc(H2.0<H3.0) g(H2.1<H3.1) g(H2.1<H2.1) c(H2.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_s2_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'goto:H2;goto:H2;next;goto:H1;goto:H3;first;first;last;last;prev', 'ListPlus host, part A, Edit_s2_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|goto:H2=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|goto:H2=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H2.1) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.3) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.3)' +
            '|next=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|goto:H1=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H3.1)' +
            '|goto:H3=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.3) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.3) hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H3.1)' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.3) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H1.3)' +
            '|last=No:' +
            '|prev=Yes:hg(H2.0<H3.0) hc(H2.0<H3.0) g(H2.3<H3.1) g(H2.2<H2.3) g(H2.1<H2.2) g(H2.3<H2.1) g(H2.3<H2.3) c(H2.3<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure Edit_chg1()
    begin
        Check('H1:2,H2:2', false, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'ListPlus host, part A, Edit_chg1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.1<H2.2) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.2<H2.1) g(H1.1<H1.2) g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H2.1)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure View_chg1()
    begin
        Check('H1:2,H2:2', true, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'ListPlus host, part A, View_chg1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.1<H2.2) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.2<H2.1) g(H1.1<H1.2) g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H2.1)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure Edit_mv_pnext()
    begin
        Check('H1:3,H2:3', false, 'pnext;rval;first;rval;first;rval', 'ListPlus host, part A, Edit_mv_pnext',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pfirst()
    begin
        Check('H1:3,H2:3', false, 'pfirst;rval;first;rval;first;rval', 'ListPlus host, part A, Edit_mv_pfirst',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pfirst=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_plast()
    begin
        Check('H1:3,H2:3', false, 'plast;rval;first;rval;first;rval', 'ListPlus host, part A, Edit_mv_plast',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:N(H1.0<H1.3) n c(H1.0<H1.0) g(H1.3<H1.0) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pprev()
    begin
        Check('H1:3,H2:3', false, 'pprev;rval;first;rval;first;rval', 'ListPlus host, part A, Edit_mv_pprev',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pprev=No:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pgoto()
    begin
        Check('H1:3,H2:3', false, 'pgoto:2;rval;first;rval;first;rval', 'ListPlus host, part A, Edit_mv_pgoto',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgoto:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pgorec()
    begin
        Check('H1:3,H2:3', false, 'pgorec:2;rval;first;rval;first;rval', 'ListPlus host, part A, Edit_mv_pgorec',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgorec:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_plprev()
    begin
        Check('H1:3,H2:3', false, 'plast;pprev;rval;first;rval;first;rval', 'ListPlus host, part A, Edit_mv_plprev',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:N(H1.0<H1.3) n c(H1.0<H1.0) g(H1.3<H1.0) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|pprev=Yes:g(H1.2<H1.3) g(H1.2<H1.2) c(H1.2<H1.3)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pnext()
    begin
        Check('H1:3,H2:3', true, 'pnext;rval;first;rval;first;rval', 'ListPlus host, part A, View_mv_pnext',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pfirst()
    begin
        Check('H1:3,H2:3', true, 'pfirst;rval;first;rval;first;rval', 'ListPlus host, part A, View_mv_pfirst',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pfirst=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_plast()
    begin
        Check('H1:3,H2:3', true, 'plast;rval;first;rval;first;rval', 'ListPlus host, part A, View_mv_plast',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pprev()
    begin
        Check('H1:3,H2:3', true, 'pprev;rval;first;rval;first;rval', 'ListPlus host, part A, View_mv_pprev',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pprev=No:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pgoto()
    begin
        Check('H1:3,H2:3', true, 'pgoto:2;rval;first;rval;first;rval', 'ListPlus host, part A, View_mv_pgoto',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgoto:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pgorec()
    begin
        Check('H1:3,H2:3', true, 'pgorec:2;rval;first;rval;first;rval', 'ListPlus host, part A, View_mv_pgorec',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgorec:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_plprev()
    begin
        Check('H1:3,H2:3', true, 'plast;pprev;rval;first;rval;first;rval', 'ListPlus host, part A, View_mv_plprev',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|pprev=Yes:g(H1.2<H1.3) g(H1.2<H1.2) c(H1.2<H1.3)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    local procedure Check(Hosts: Text; ViewMode: Boolean; Steps: Text; Cell: Text; Expected: Text)
    var
        Rows: Codeunit "LT PRX Rows";
        P: TestPage "LT PRX ListPlus A";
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

    local procedure Act(var P: TestPage "LT PRX ListPlus A"; What: Text) R: Text
    var
        Line: Record "LT PRX Line";
        Rows: Codeunit "LT PRX Rows";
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
            What = 'pfirst':
                R := Format(P.Lines.First());
            What = 'pnext':
                R := Format(P.Lines.Next());
            What = 'plast':
                R := Format(P.Lines.Last());
            What = 'pprev':
                R := Format(P.Lines.Previous());
            What = 'rval':
                R := P.Lines.HC.Value() + ',' + P.Lines.Descr.Value();
            What.StartsWith('goto:'):
                R := Format(P.GoToKey(CopyStr(What, 6)));
            What.StartsWith('pgoto:'):
                R := Format(P.Lines.GoToKey('H1', 20000));
            What.StartsWith('chg:'):
                Rows.ModifyLine(RowNo(CopyStr(What, 5)));
            What.StartsWith('pgorec:'):
                begin
                    Line.Get('H1', 20000);
                    R := Format(P.Lines.GoToRecord(Line));
                end;
        end;
    end;

    local procedure RowNo(T: Text) Result: Integer
    begin
        Evaluate(Result, T);
    end;
}

page 70210 "LT PRX NoType A"
{
    SourceTable = "LT PRX Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            part(Lines; "LT PRX Part A")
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
        Log: Codeunit "LT PRX Log";
}

codeunit 70211 "LT PRX T NoType A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PRX Log";

    [Test]
    procedure Edit_s1_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'next;prev;next;next;prev;last;first', 'NoType host, part A, Edit_s1_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|next=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|prev=Yes:hg(H2.0<H3.0) hc(H2.0<H3.0) g(H2.1<H3.1) g(H2.1<H2.1) c(H2.1<H3.1)' +
            '|last=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_s2_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'goto:H2;goto:H2;next;goto:H1;goto:H3;first;first;last;last;prev', 'NoType host, part A, Edit_s2_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|goto:H2=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|goto:H2=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.1<H2.1) g(H1.1<H1.1) c(H1.1<H2.1) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|next=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|goto:H1=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|goto:H3=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.1<H2.1) c(H2.1<H1.1) hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.1<H3.1) g(H1.1<H1.1) c(H1.1<H3.1)' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.1) g(H3.1<H3.1) c(H3.1<H1.1)' +
            '|last=No:' +
            '|prev=Yes:hg(H2.0<H3.0) hc(H2.0<H3.0) g(H2.1<H3.1) g(H2.1<H2.1) c(H2.1<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_s2_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'goto:H2;goto:H2;next;goto:H1;goto:H3;first;first;last;last;prev', 'NoType host, part A, Edit_s2_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|goto:H2=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|goto:H2=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.3<H2.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H2.1) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.3) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.3)' +
            '|next=Yes:hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|goto:H1=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H3.1)' +
            '|goto:H3=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0) hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.3) g(H2.2<H2.1) g(H2.3<H2.2) g(H2.1<H2.3) g(H2.1<H2.1) c(H2.1<H1.3) hg(H3.0<H2.0) hc(H3.0<H2.0) g(H3.1<H2.1) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H2.1)' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0) g(H1.3<H3.1) g(H1.2<H1.3) g(H1.1<H1.2) g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H3.1)' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0) g(H3.1<H1.3) g(H3.2<H3.1) g(H3.3<H3.2) g(H3.1<H3.3) g(H3.1<H3.1) c(H3.1<H1.3)' +
            '|last=No:' +
            '|prev=Yes:hg(H2.0<H3.0) hc(H2.0<H3.0) g(H2.3<H3.1) g(H2.2<H2.3) g(H2.1<H2.2) g(H2.3<H2.1) g(H2.3<H2.3) c(H2.3<H3.1)' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure Edit_chg1()
    begin
        Check('H1:2,H2:2', false, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'NoType host, part A, Edit_chg1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.1<H2.2) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.2<H2.1) g(H1.1<H1.2) g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H2.1)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure View_chg1()
    begin
        Check('H1:2,H2:2', true, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'NoType host, part A, View_chg1',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.1<H1.2) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0) g(H2.1<H1.1) g(H2.2<H2.1) g(H2.1<H2.2) g(H2.1<H2.1) c(H2.1<H1.1)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0) g(H1.2<H2.1) g(H1.1<H1.2) g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H2.1)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure Edit_mv_pnext()
    begin
        Check('H1:3,H2:3', false, 'pnext;rval;first;rval;first;rval', 'NoType host, part A, Edit_mv_pnext',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pfirst()
    begin
        Check('H1:3,H2:3', false, 'pfirst;rval;first;rval;first;rval', 'NoType host, part A, Edit_mv_pfirst',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pfirst=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_plast()
    begin
        Check('H1:3,H2:3', false, 'plast;rval;first;rval;first;rval', 'NoType host, part A, Edit_mv_plast',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:N(H1.0<H1.3) n c(H1.0<H1.0) g(H1.3<H1.0) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pprev()
    begin
        Check('H1:3,H2:3', false, 'pprev;rval;first;rval;first;rval', 'NoType host, part A, Edit_mv_pprev',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pprev=No:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pgoto()
    begin
        Check('H1:3,H2:3', false, 'pgoto:2;rval;first;rval;first;rval', 'NoType host, part A, Edit_mv_pgoto',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgoto:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_pgorec()
    begin
        Check('H1:3,H2:3', false, 'pgorec:2;rval;first;rval;first;rval', 'NoType host, part A, Edit_mv_pgorec',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgorec:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_mv_plprev()
    begin
        Check('H1:3,H2:3', false, 'plast;pprev;rval;first;rval;first;rval', 'NoType host, part A, Edit_mv_plprev',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:N(H1.0<H1.3) n c(H1.0<H1.0) g(H1.3<H1.0) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|pprev=Yes:g(H1.2<H1.3) g(H1.2<H1.2) c(H1.2<H1.3)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pnext()
    begin
        Check('H1:3,H2:3', true, 'pnext;rval;first;rval;first;rval', 'NoType host, part A, View_mv_pnext',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pnext=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pfirst()
    begin
        Check('H1:3,H2:3', true, 'pfirst;rval;first;rval;first;rval', 'NoType host, part A, View_mv_pfirst',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pfirst=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_plast()
    begin
        Check('H1:3,H2:3', true, 'plast;rval;first;rval;first;rval', 'NoType host, part A, View_mv_plast',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pprev()
    begin
        Check('H1:3,H2:3', true, 'pprev;rval;first;rval;first;rval', 'NoType host, part A, View_mv_pprev',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pprev=No:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pgoto()
    begin
        Check('H1:3,H2:3', true, 'pgoto:2;rval;first;rval;first;rval', 'NoType host, part A, View_mv_pgoto',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgoto:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_pgorec()
    begin
        Check('H1:3,H2:3', true, 'pgorec:2;rval;first;rval;first;rval', 'NoType host, part A, View_mv_pgorec',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|pgorec:2=Yes:g(H1.2<H1.1) g(H1.2<H1.2) c(H1.2<H1.1)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure View_mv_plprev()
    begin
        Check('H1:3,H2:3', true, 'plast;pprev;rval;first;rval;first;rval', 'NoType host, part A, View_mv_plprev',
            '|open:hg(H1.0<.0) hc(H1.0<.0) g(H1.1<.0) g(H1.2<H1.1) g(H1.3<H1.2) g(H1.1<H1.3) g(H1.1<H1.1) c(H1.1<H1.0)' +
            '|plast=Yes:g(H1.3<H1.1) g(H1.3<H1.3) c(H1.3<H1.1)' +
            '|pprev=Yes:g(H1.2<H1.3) g(H1.2<H1.2) c(H1.2<H1.3)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    local procedure Check(Hosts: Text; ViewMode: Boolean; Steps: Text; Cell: Text; Expected: Text)
    var
        Rows: Codeunit "LT PRX Rows";
        P: TestPage "LT PRX NoType A";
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

    local procedure Act(var P: TestPage "LT PRX NoType A"; What: Text) R: Text
    var
        Line: Record "LT PRX Line";
        Rows: Codeunit "LT PRX Rows";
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
            What = 'pfirst':
                R := Format(P.Lines.First());
            What = 'pnext':
                R := Format(P.Lines.Next());
            What = 'plast':
                R := Format(P.Lines.Last());
            What = 'pprev':
                R := Format(P.Lines.Previous());
            What = 'rval':
                R := P.Lines.HC.Value() + ',' + P.Lines.Descr.Value();
            What.StartsWith('goto:'):
                R := Format(P.GoToKey(CopyStr(What, 6)));
            What.StartsWith('pgoto:'):
                R := Format(P.Lines.GoToKey('H1', 20000));
            What.StartsWith('chg:'):
                Rows.ModifyLine(RowNo(CopyStr(What, 5)));
            What.StartsWith('pgorec:'):
                begin
                    Line.Get('H1', 20000);
                    R := Format(P.Lines.GoToRecord(Line));
                end;
        end;
    end;

    local procedure RowNo(T: Text) Result: Integer
    begin
        Evaluate(Result, T);
    end;
}
