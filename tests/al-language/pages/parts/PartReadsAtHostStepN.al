// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpart/testpart-data-type
// Scope: in-scope
// Fixtures used: LT PRX Header/Line/Log/Rows and LT PRX Part N (PartReadsAtHostStepObjects.al), Assert
// local object: one host page per page type, because the page type is under test.
// Measures what a TestPage reads from a subpage part around a host step, for part N, without any trigger:
// which row the part stands on and which triggers ran, step by step. One test per cell.
// The expected text holds one piece per step: |step=result:triggers. A trigger reads
// name(Header.Row<xHeader.xRow); an h prefix is a host trigger; N = OnNewRecord, g = OnAfterGetRecord,
// c = OnAfterGetCurrRecord. The last piece lists the stored headers and the number of stored lines.
// Every expected text is the answer of BC 28.5; other versions are checked by the corpus CI.
// BC versions: 28.5 local; 27 and 29 by the corpus CI.

page 70226 "LT PRX List N"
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
            part(Lines; "LT PRX Part N")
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

codeunit 70227 "LT PRX T List N"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PRX Log";

    [Test]
    procedure Edit_chg1()
    begin
        Check('H1:2,H2:2', false, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'List host, part N, Edit_chg1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0)' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure Edit_chg2()
    begin
        Check('H1:2,H2:2', false, 'rval;chg:2;first;pnext;rval', 'List host, part N, Edit_chg2',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|rval=H1,row1:' +
            '|chg:2=:' +
            '|first=Yes:' +
            '|pnext=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure Edit_del1()
    begin
        Check('H1:2,H2:2', false, 'rval;del:1;first;rval;pnext;rval', 'List host, part N, Edit_del1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|rval=H1,row1:' +
            '|del:1=:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|pnext=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/3');
    end;

    [Test]
    procedure Edit_ins()
    begin
        Check('H1:2,H2:2', false, 'rval;ins;first;rval;pfirst;rval', 'List host, part N, Edit_ins',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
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
        Check('H1:2', false, 'rval;chg:1;last;rval;last;rval', 'List host, part N, Edit_last1',
            '|open:hg(H1.0<.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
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
        Check('H1:2,H2:2', true, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'List host, part N, View_chg1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0)' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure View_chg2()
    begin
        Check('H1:2,H2:2', true, 'rval;chg:2;first;pnext;rval', 'List host, part N, View_chg2',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|rval=H1,row1:' +
            '|chg:2=:' +
            '|first=Yes:' +
            '|pnext=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure View_del1()
    begin
        Check('H1:2,H2:2', true, 'rval;del:1;first;rval;pnext;rval', 'List host, part N, View_del1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|rval=H1,row1:' +
            '|del:1=:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|pnext=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/3');
    end;

    [Test]
    procedure View_ins()
    begin
        Check('H1:2,H2:2', true, 'rval;ins;first;rval;pfirst;rval', 'List host, part N, View_ins',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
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
        Check('H1:2', true, 'rval;chg:1;last;rval;last;rval', 'List host, part N, View_last1',
            '|open:hg(H1.0<.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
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
        Check('H1:3,H2:3', false, 'pnext;rval;first;rval;first;rval', 'List host, part N, Edit_mv_pnext',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|pnext=Yes:' +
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
        Check('H1:3,H2:3', false, 'pfirst;rval;first;rval;first;rval', 'List host, part N, Edit_mv_pfirst',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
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
        Check('H1:3,H2:3', false, 'plast;rval;first;rval;first;rval', 'List host, part N, Edit_mv_plast',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|plast=Yes:' +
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
        Check('H1:3,H2:3', false, 'pprev;rval;first;rval;first;rval', 'List host, part N, Edit_mv_pprev',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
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
        Check('H1:3,H2:3', false, 'pgoto:2;rval;first;rval;first;rval', 'List host, part N, Edit_mv_pgoto',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|pgoto:2=Yes:' +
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
        Check('H1:3,H2:3', false, 'pgorec:2;rval;first;rval;first;rval', 'List host, part N, Edit_mv_pgorec',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|pgorec:2=Yes:' +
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
        Check('H1:3,H2:3', false, 'plast;pprev;rval;first;rval;first;rval', 'List host, part N, Edit_mv_plprev',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|plast=Yes:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_prev_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'next;rval;prev;rval;first;rval;pprev;rval', 'List host, part N, Edit_prev_1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0)' +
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
        Check('H1:1,H2:1,H3:1', false, 'last;rval;first;rval;pnext;rval', 'List host, part N, Edit_first_1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H1.0)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0)' +
            '|rval=H1,row1:' +
            '|pnext=Yes:' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_prev_2()
    begin
        Check('H1:2,H2:2,H3:2', false, 'next;rval;prev;rval;first;rval;pprev;rval', 'List host, part N, Edit_prev_2',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0)' +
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
        Check('H1:2,H2:2,H3:2', false, 'last;rval;first;rval;pnext;rval', 'List host, part N, Edit_first_2',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H1.0)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0)' +
            '|rval=H1,row2:' +
            '|pnext=Yes:' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/6');
    end;

    [Test]
    procedure Edit_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'next;rval;prev;rval;first;rval;pprev;rval', 'List host, part N, Edit_prev_3',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure Edit_first_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'last;rval;first;rval;pnext;rval', 'List host, part N, Edit_first_3',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H1.0)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0)' +
            '|rval=H1,row3:' +
            '|pnext=Yes:' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_prev_1()
    begin
        Check('H1:1,H2:1,H3:1', true, 'next;rval;prev;rval;first;rval;pprev;rval', 'List host, part N, View_prev_1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0)' +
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
        Check('H1:1,H2:1,H3:1', true, 'last;rval;first;rval;pnext;rval', 'List host, part N, View_first_1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|last=Yes:hg(H3.0<H1.0) hg(H3.0<H3.0) hc(H3.0<H1.0)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0)' +
            '|rval=H1,row1:' +
            '|pnext=No:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure View_prev_2()
    begin
        Check('H1:2,H2:2,H3:2', true, 'next;rval;prev;rval;first;rval;pprev;rval', 'List host, part N, View_prev_2',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0)' +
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
        Check('H1:2,H2:2,H3:2', true, 'last;rval;first;rval;pnext;rval', 'List host, part N, View_first_2',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|last=Yes:hg(H3.0<H1.0) hg(H3.0<H3.0) hc(H3.0<H1.0)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0)' +
            '|rval=H1,row2:' +
            '|pnext=No:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/6');
    end;

    [Test]
    procedure View_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'next;rval;prev;rval;first;rval;pprev;rval', 'List host, part N, View_prev_3',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_first_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'last;rval;first;rval;pnext;rval', 'List host, part N, View_first_3',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|last=Yes:hg(H3.0<H1.0) hg(H3.0<H3.0) hc(H3.0<H1.0)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0)' +
            '|rval=H1,row3:' +
            '|pnext=No:' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    local procedure Check(Hosts: Text; ViewMode: Boolean; Steps: Text; Cell: Text; Expected: Text)
    var
        Rows: Codeunit "LT PRX Rows";
        P: TestPage "LT PRX List N";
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

    local procedure Act(var P: TestPage "LT PRX List N"; What: Text) R: Text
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

page 70227 "LT PRX Card N"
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
            part(Lines; "LT PRX Part N")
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

codeunit 70228 "LT PRX T Card N"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PRX Log";

    [Test]
    procedure Edit_chg1()
    begin
        Check('H1:2,H2:2', false, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'Card host, part N, Edit_chg1',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure Edit_chg2()
    begin
        Check('H1:2,H2:2', false, 'rval;chg:2;first;pnext;rval', 'Card host, part N, Edit_chg2',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|rval=H1,row1:' +
            '|chg:2=:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|pnext=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure Edit_del1()
    begin
        Check('H1:2,H2:2', false, 'rval;del:1;first;rval;pnext;rval', 'Card host, part N, Edit_del1',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|rval=H1,row1:' +
            '|del:1=:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|pnext=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/3');
    end;

    [Test]
    procedure Edit_ins()
    begin
        Check('H1:2,H2:2', false, 'rval;ins;first;rval;pfirst;rval', 'Card host, part N, Edit_ins',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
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
        Check('H1:2', false, 'rval;chg:1;last;rval;last;rval', 'Card host, part N, Edit_last1',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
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
        Check('H1:2,H2:2', true, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'Card host, part N, View_chg1',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure View_chg2()
    begin
        Check('H1:2,H2:2', true, 'rval;chg:2;first;pnext;rval', 'Card host, part N, View_chg2',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|rval=H1,row1:' +
            '|chg:2=:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|pnext=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure View_del1()
    begin
        Check('H1:2,H2:2', true, 'rval;del:1;first;rval;pnext;rval', 'Card host, part N, View_del1',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|rval=H1,row1:' +
            '|del:1=:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|pnext=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/3');
    end;

    [Test]
    procedure View_ins()
    begin
        Check('H1:2,H2:2', true, 'rval;ins;first;rval;pfirst;rval', 'Card host, part N, View_ins',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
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
        Check('H1:2', true, 'rval;chg:1;last;rval;last;rval', 'Card host, part N, View_last1',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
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
        Check('H1:3,H2:3', false, 'pnext;rval;first;rval;first;rval', 'Card host, part N, Edit_mv_pnext',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|pnext=Yes:' +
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
        Check('H1:3,H2:3', false, 'pfirst;rval;first;rval;first;rval', 'Card host, part N, Edit_mv_pfirst',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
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
        Check('H1:3,H2:3', false, 'plast;rval;first;rval;first;rval', 'Card host, part N, Edit_mv_plast',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|plast=Yes:' +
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
        Check('H1:3,H2:3', false, 'pprev;rval;first;rval;first;rval', 'Card host, part N, Edit_mv_pprev',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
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
        Check('H1:3,H2:3', false, 'pgoto:2;rval;first;rval;first;rval', 'Card host, part N, Edit_mv_pgoto',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|pgoto:2=Yes:' +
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
        Check('H1:3,H2:3', false, 'pgorec:2;rval;first;rval;first;rval', 'Card host, part N, Edit_mv_pgorec',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|pgorec:2=Yes:' +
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
        Check('H1:3,H2:3', false, 'plast;pprev;rval;first;rval;first;rval', 'Card host, part N, Edit_mv_plprev',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|plast=Yes:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/6');
    end;

    [Test]
    procedure Edit_prev_1()
    begin
        Check('H1:1,H2:1,H3:1', false, 'next;rval;prev;rval;first;rval;pprev;rval', 'Card host, part N, Edit_prev_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0)' +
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
        Check('H1:1,H2:1,H3:1', false, 'last;rval;first;rval;pnext;rval', 'Card host, part N, Edit_first_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0)' +
            '|rval=H1,row1:' +
            '|pnext=Yes:' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure Edit_prev_2()
    begin
        Check('H1:2,H2:2,H3:2', false, 'next;rval;prev;rval;first;rval;pprev;rval', 'Card host, part N, Edit_prev_2',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0)' +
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
        Check('H1:2,H2:2,H3:2', false, 'last;rval;first;rval;pnext;rval', 'Card host, part N, Edit_first_2',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0)' +
            '|rval=H1,row2:' +
            '|pnext=Yes:' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/6');
    end;

    [Test]
    procedure Edit_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'next;rval;prev;rval;first;rval;pprev;rval', 'Card host, part N, Edit_prev_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure Edit_first_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'last;rval;first;rval;pnext;rval', 'Card host, part N, Edit_first_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0)' +
            '|rval=H1,row3:' +
            '|pnext=Yes:' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_prev_1()
    begin
        Check('H1:1,H2:1,H3:1', true, 'next;rval;prev;rval;first;rval;pprev;rval', 'Card host, part N, View_prev_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0)' +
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
        Check('H1:1,H2:1,H3:1', true, 'last;rval;first;rval;pnext;rval', 'Card host, part N, View_first_1',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0)' +
            '|rval=H1,row1:' +
            '|pnext=No:' +
            '|rval=H1,row1:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/3');
    end;

    [Test]
    procedure View_prev_2()
    begin
        Check('H1:2,H2:2,H3:2', true, 'next;rval;prev;rval;first;rval;pprev;rval', 'Card host, part N, View_prev_2',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0)' +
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
        Check('H1:2,H2:2,H3:2', true, 'last;rval;first;rval;pnext;rval', 'Card host, part N, View_first_2',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0)' +
            '|rval=H1,row2:' +
            '|pnext=No:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/6');
    end;

    [Test]
    procedure View_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'next;rval;prev;rval;first;rval;pprev;rval', 'Card host, part N, View_prev_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_first_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'last;rval;first;rval;pnext;rval', 'Card host, part N, View_first_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0)' +
            '|rval=H1,row3:' +
            '|pnext=No:' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    local procedure Check(Hosts: Text; ViewMode: Boolean; Steps: Text; Cell: Text; Expected: Text)
    var
        Rows: Codeunit "LT PRX Rows";
        P: TestPage "LT PRX Card N";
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

    local procedure Act(var P: TestPage "LT PRX Card N"; What: Text) R: Text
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

page 70228 "LT PRX Doc N"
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
            part(Lines; "LT PRX Part N")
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

codeunit 70229 "LT PRX T Doc N"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PRX Log";

    [Test]
    procedure Edit_chg1()
    begin
        Check('H1:2,H2:2', false, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'Doc host, part N, Edit_chg1',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure View_chg1()
    begin
        Check('H1:2,H2:2', true, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'Doc host, part N, View_chg1',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure Edit_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'next;rval;prev;rval;first;rval;pprev;rval', 'Doc host, part N, Edit_prev_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure Edit_first_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'last;rval;first;rval;pnext;rval', 'Doc host, part N, Edit_first_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0)' +
            '|rval=H1,row3:' +
            '|pnext=Yes:' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'next;rval;prev;rval;first;rval;pprev;rval', 'Doc host, part N, View_prev_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_first_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'last;rval;first;rval;pnext;rval', 'Doc host, part N, View_first_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0)' +
            '|rval=H1,row3:' +
            '|pnext=No:' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    local procedure Check(Hosts: Text; ViewMode: Boolean; Steps: Text; Cell: Text; Expected: Text)
    var
        Rows: Codeunit "LT PRX Rows";
        P: TestPage "LT PRX Doc N";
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

    local procedure Act(var P: TestPage "LT PRX Doc N"; What: Text) R: Text
    var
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
            What = 'pnext':
                R := Format(P.Lines.Next());
            What = 'pprev':
                R := Format(P.Lines.Previous());
            What = 'rval':
                R := P.Lines.HC.Value() + ',' + P.Lines.Descr.Value();
            What.StartsWith('chg:'):
                Rows.ModifyLine(RowNo(CopyStr(What, 5)));
        end;
    end;

    local procedure RowNo(T: Text) Result: Integer
    begin
        Evaluate(Result, T);
    end;
}

page 70229 "LT PRX Wksh N"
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
            part(Lines; "LT PRX Part N")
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

codeunit 70230 "LT PRX T Wksh N"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PRX Log";

    [Test]
    procedure Edit_chg1()
    begin
        Check('H1:2,H2:2', false, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'Wksh host, part N, Edit_chg1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0)' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure View_chg1()
    begin
        Check('H1:2,H2:2', true, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'Wksh host, part N, View_chg1',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|first=Yes:' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0)' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure Edit_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'next;rval;prev;rval;first;rval;pprev;rval', 'Wksh host, part N, Edit_prev_3',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure Edit_first_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'last;rval;first;rval;pnext;rval', 'Wksh host, part N, Edit_first_3',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H1.0)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0)' +
            '|rval=H1,row3:' +
            '|pnext=Yes:' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'next;rval;prev;rval;first;rval;pprev;rval', 'Wksh host, part N, View_prev_3',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hg(H2.0<H2.0) hc(H2.0<H1.0)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hg(H1.0<H1.0) hc(H1.0<H2.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_first_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'last;rval;first;rval;pnext;rval', 'Wksh host, part N, View_first_3',
            '|open:hg(H1.0<.0) hg(H2.0<H1.0) hg(H3.0<H2.0) hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<.0)' +
            '|last=Yes:hN(.0<H3.0) hc(.0<.0) hg(H3.0<.0) hg(H3.0<H3.0) hc(H3.0<H1.0)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hg(H1.0<H1.0) hc(H1.0<H3.0)' +
            '|rval=H1,row3:' +
            '|pnext=Yes:' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    local procedure Check(Hosts: Text; ViewMode: Boolean; Steps: Text; Cell: Text; Expected: Text)
    var
        Rows: Codeunit "LT PRX Rows";
        P: TestPage "LT PRX Wksh N";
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

    local procedure Act(var P: TestPage "LT PRX Wksh N"; What: Text) R: Text
    var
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
            What = 'pnext':
                R := Format(P.Lines.Next());
            What = 'pprev':
                R := Format(P.Lines.Previous());
            What = 'rval':
                R := P.Lines.HC.Value() + ',' + P.Lines.Descr.Value();
            What.StartsWith('chg:'):
                Rows.ModifyLine(RowNo(CopyStr(What, 5)));
        end;
    end;

    local procedure RowNo(T: Text) Result: Integer
    begin
        Evaluate(Result, T);
    end;
}

page 70230 "LT PRX ListPlus N"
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
            part(Lines; "LT PRX Part N")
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

codeunit 70231 "LT PRX T ListPlus N"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PRX Log";

    [Test]
    procedure Edit_chg1()
    begin
        Check('H1:2,H2:2', false, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'ListPlus host, part N, Edit_chg1',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure View_chg1()
    begin
        Check('H1:2,H2:2', true, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'ListPlus host, part N, View_chg1',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure Edit_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'next;rval;prev;rval;first;rval;pprev;rval', 'ListPlus host, part N, Edit_prev_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure Edit_first_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'last;rval;first;rval;pnext;rval', 'ListPlus host, part N, Edit_first_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0)' +
            '|rval=H1,row3:' +
            '|pnext=Yes:' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'next;rval;prev;rval;first;rval;pprev;rval', 'ListPlus host, part N, View_prev_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_first_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'last;rval;first;rval;pnext;rval', 'ListPlus host, part N, View_first_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0)' +
            '|rval=H1,row3:' +
            '|pnext=No:' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    local procedure Check(Hosts: Text; ViewMode: Boolean; Steps: Text; Cell: Text; Expected: Text)
    var
        Rows: Codeunit "LT PRX Rows";
        P: TestPage "LT PRX ListPlus N";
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

    local procedure Act(var P: TestPage "LT PRX ListPlus N"; What: Text) R: Text
    var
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
            What = 'pnext':
                R := Format(P.Lines.Next());
            What = 'pprev':
                R := Format(P.Lines.Previous());
            What = 'rval':
                R := P.Lines.HC.Value() + ',' + P.Lines.Descr.Value();
            What.StartsWith('chg:'):
                Rows.ModifyLine(RowNo(CopyStr(What, 5)));
        end;
    end;

    local procedure RowNo(T: Text) Result: Integer
    begin
        Evaluate(Result, T);
    end;
}

page 70231 "LT PRX NoType N"
{
    SourceTable = "LT PRX Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            part(Lines; "LT PRX Part N")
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

codeunit 70237 "LT PRX T NoType N"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PRX Log";

    [Test]
    procedure Edit_chg1()
    begin
        Check('H1:2,H2:2', false, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'NoType host, part N, Edit_chg1',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure View_chg1()
    begin
        Check('H1:2,H2:2', true, 'rval;chg:1;rval;first;rval;first;rval;next;prev;rval', 'NoType host, part N, View_chg1',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|rval=H1,row1:' +
            '|chg:1=:' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row1:' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0)' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0)' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm]/4');
    end;

    [Test]
    procedure Edit_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'next;rval;prev;rval;first;rval;pprev;rval', 'NoType host, part N, Edit_prev_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure Edit_first_3()
    begin
        Check('H1:3,H2:3,H3:3', false, 'last;rval;first;rval;pnext;rval', 'NoType host, part N, Edit_first_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0)' +
            '|rval=H1,row3:' +
            '|pnext=Yes:' +
            '|rval=H1,:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_prev_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'next;rval;prev;rval;first;rval;pprev;rval', 'NoType host, part N, View_prev_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|next=Yes:hg(H2.0<H1.0) hc(H2.0<H1.0)' +
            '|rval=H2,row1:' +
            '|prev=Yes:hg(H1.0<H2.0) hc(H1.0<H2.0)' +
            '|rval=H1,row3:' +
            '|first=Yes:hg(H1.0<H1.0) hc(H1.0<H1.0)' +
            '|rval=H1,row3:' +
            '|pprev=Yes:' +
            '|rval=H1,row2:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    [Test]
    procedure View_first_3()
    begin
        Check('H1:3,H2:3,H3:3', true, 'last;rval;first;rval;pnext;rval', 'NoType host, part N, View_first_3',
            '|open:hg(H1.0<.0) hc(H1.0<.0)' +
            '|last=Yes:hg(H3.0<H1.0) hc(H3.0<H1.0)' +
            '|rval=H3,row1:' +
            '|first=Yes:hg(H1.0<H3.0) hc(H1.0<H3.0)' +
            '|rval=H1,row3:' +
            '|pnext=No:' +
            '|rval=H1,row3:' +
            '|close:' +
            '|rows:[H1,nm][H2,nm][H3,nm]/9');
    end;

    local procedure Check(Hosts: Text; ViewMode: Boolean; Steps: Text; Cell: Text; Expected: Text)
    var
        Rows: Codeunit "LT PRX Rows";
        P: TestPage "LT PRX NoType N";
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

    local procedure Act(var P: TestPage "LT PRX NoType N"; What: Text) R: Text
    var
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
            What = 'pnext':
                R := Format(P.Lines.Next());
            What = 'pprev':
                R := Format(P.Lines.Previous());
            What = 'rval':
                R := P.Lines.HC.Value() + ',' + P.Lines.Descr.Value();
            What.StartsWith('chg:'):
                Rows.ModifyLine(RowNo(CopyStr(What, 5)));
        end;
    end;

    local procedure RowNo(T: Text) Result: Integer
    begin
        Evaluate(Result, T);
    end;
}
