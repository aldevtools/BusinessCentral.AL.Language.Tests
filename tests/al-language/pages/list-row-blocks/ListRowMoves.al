// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-next-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-new-method
// Scope: in-scope (Cloud). TestPage.
// local object: what a move on a list page or a standalone ListPart reads after rows were loaded, changed or deleted behind the page
// Fixtures used: Probe Observer (codeunit 69160); own table 87000, log codeunits 87000 and 87010..87014 (ListRowMovesLogs.al), pages 87000..87003, test codeunits 87001..87004
// Probe (al-runtime-rs issue 11066). A name is <L list|P ListPart>_<rows>_<state before>_<change behind the page>_<move>.
//   State: open (just opened with OpenEdit), w20/w21/w40 (walked there with Next), last (after Last()).
//   Change: none, del5 (row 5 deleted), delprev (row before the cursor deleted), delcur (cursor row deleted), app (row appended), ins (row 10.5).
//   Move: first, next, prev, last, gkh (GoToKey row 3), gkn (GoToKey the last row), new (New()), newt (New() on a page with OnNewRecord).
//   Every cell then calls Next() once more. Log: r OnAfterGetRecord, c OnAfterGetCurrRecord, n+/n- OnNewRecord (BelowxRec true/false);
//   each is <Rec row>x<xRec row>, and a..b is a run of consecutive rows.
// Result: measured on a local BC 28.5; see the expected strings.
// Versions: 27.5 and 29.0 reload more rows than 28.5 (more OnAfterGetRecord runs) after GoToKey, Last or Previous behind rows that
//   were deleted or changed; those cells carry both strings. Of each major only that one minor was measured.
// BC versions: 27, 28, 29 by CI
table 87000 "LT MV Line"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Head No."; Code[20]) { }
        field(2; "No."; Integer) { }
        field(3; Val; Code[10]) { }
    }
    keys { key(PK; "Head No.", "No.") { Clustered = true; } }
}

page 87000 "LT MV List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT MV Line";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { }
                field(Val; Rec.Val) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT MV Trace";
    begin
        Log.Add('r', Rec."No.", xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT MV Trace";
    begin
        Log.Add('c', Rec."No.", xRec."No.");
    end;
}

page 87001 "LT MV List New"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT MV Line";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { }
                field(Val; Rec.Val) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT MV Trace LN";
    begin
        Log.Add('r', Rec."No.", xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT MV Trace LN";
    begin
        Log.Add('c', Rec."No.", xRec."No.");
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT MV Trace LN";
    begin
        if BelowxRec then
            Log.Add('n+', Rec."No.", xRec."No.")
        else
            Log.Add('n-', Rec."No.", xRec."No.");
    end;
}

page 87002 "LT MV Part"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT MV Line";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { }
                field(Val; Rec.Val) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT MV Trace P";
    begin
        Log.Add('r', Rec."No.", xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT MV Trace P";
    begin
        Log.Add('c', Rec."No.", xRec."No.");
    end;
}

page 87003 "LT MV Part New"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT MV Line";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { }
                field(Val; Rec.Val) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT MV Trace PN";
    begin
        Log.Add('r', Rec."No.", xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT MV Trace PN";
    begin
        Log.Add('c', Rec."No.", xRec."No.");
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT MV Trace PN";
    begin
        if BelowxRec then
            Log.Add('n+', Rec."No.", xRec."No.")
        else
            Log.Add('n-', Rec."No.", xRec."No.");
    end;
}

codeunit 87001 "MV L"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT MV Trace";
        Observer: Codeunit "Probe Observer";
        Got: Text;

    local procedure Obs(Name: Text; V: Text)
    begin
        Got += Name + '=' + V.TrimEnd() + '|';
    end;

    local procedure Ins(No: Integer)
    var
        Line: Record "LT MV Line";
    begin
        Line."Head No." := 'H2';
        Line."No." := No;
        Line.Val := 'OLD';
        Line.Insert();
    end;

    local procedure Del(No: Integer)
    var
        Line: Record "LT MV Line";
    begin
        Line.Get('H2', No);
        Line.Delete();
    end;

    local procedure Stand(var Pg: TestPage "LT MV List"): Text
    var
        T: Text;
    begin
        if not TryStand(Pg, T) then
            exit('ERR ' + GetLastErrorText());
        exit(T);
    end;

    [TryFunction]
    local procedure TryStand(var Pg: TestPage "LT MV List"; var T: Text)
    var
        I: Integer;
    begin
        T := Pg."No.".Value();
        if Evaluate(I, T) then
            T := Format(I / 10, 0, 9);
    end;

    [TryFunction]
    local procedure TryMove(var Pg: TestPage "LT MV List"; Move: Text; N: Integer; var Ret: Text)
    begin
        Ret := '-';
        case Move of
            'first':
                Ret := Format(Pg.First(), 0, 2);
            'next':
                Ret := Format(Pg.Next(), 0, 2);
            'prev':
                Ret := Format(Pg.Previous(), 0, 2);
            'last':
                Ret := Format(Pg.Last(), 0, 2);
            'gkh':
                Ret := Format(Pg.GoToKey('H2', 30), 0, 2);
            'gkn':
                Ret := Format(Pg.GoToKey('H2', N * 10), 0, 2);
            'new', 'newt':
                Pg.New();
        end;
    end;

    local procedure Act(var Pg: TestPage "LT MV List"; Move: Text; N: Integer; Name: Text)
    var
        Ret: Text;
    begin
        if not TryMove(Pg, Move, N, Ret) then
            Ret := 'ERR ' + GetLastErrorText();
        Obs(Name, Ret + ' @' + Stand(Pg) + ' ' + Log.Take());
    end;

    local procedure Cell(N: Integer; State: Text; Change: Text; Move: Text; Expected: Text)
    var
        Line: Record "LT MV Line";
        Pg: TestPage "LT MV List";
        I: Integer;
        Cur: Integer;
    begin
        Got := '';
        Line.DeleteAll();
        for I := 1 to N do
            Ins(I * 10);
        Commit();
        Log.Take();
        Pg.OpenEdit();
        Obs('open', Log.Take());
        Cur := 1;
        case State of
            'w20':
                Cur := 20;
            'w21':
                Cur := 21;
            'w40':
                Cur := 40;
        end;
        for I := 2 to Cur do
            Pg.Next();
        if State = 'last' then begin
            Pg.Last();
            Cur := N;
        end;
        Obs('state', '@' + Stand(Pg));
        Log.Take();
        case Change of
            'del5':
                Del(50);
            'delprev':
                Del((Cur - 1) * 10);
            'delcur':
                Del(Cur * 10);
            'app':
                Ins((N + 1) * 10);
            'ins':
                Ins(105);
        end;
        Commit();
        Act(Pg, Move, N, 'move');
        Act(Pg, 'next', N, 'then');
        Observer.Observe('cell', Got);
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    [Test]
    procedure L_21_last_delcur_last()
    begin
#if BC28PLUS and not BC29PLUS
        Cell(21, 'last', 'delcur', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @20 c0x0;c0x0;r20x0;r20x20;c20x21|then=1 @0 c0x0|');
#else
        Cell(21, 'last', 'delcur', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @1 c0x0;c0x0;r1..20x0..19;r1x20;r1x1;c1x21|then=1 @2 r2x1;r2x2;c2x1|');
#endif
    end;

    [Test]
    procedure L_21_last_none_last()
    begin
        Cell(21, 'last', 'none', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @21 c0x0;c0x0;r21x0;r21x21;c21x21|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_21_last_del5_last()
    begin
        Cell(21, 'last', 'del5', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @21 c0x0;c0x0;r21x0;r21x21;c21x21|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_21_last_app_last()
    begin
        Cell(21, 'last', 'app', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @21 c0x0;c0x0;r21x0;r21x21;c21x21|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_21_last_app_next()
    begin
        Cell(21, 'last', 'app', 'next', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @0 c0x0|then=0 @0|');
    end;

    [Test]
    procedure L_21_last_delprev_prev()
    begin
#if BC28PLUS and not BC29PLUS
        Cell(21, 'last', 'delprev', 'prev', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @19 r21x21;c21x21;r19x21;r19x19;c19x20|then=1 @21 r21x19;r21x21;c21x19|');
#else
        Cell(21, 'last', 'delprev', 'prev', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @21 r21x21;c21x21;r21x21;r19x21;r18..1x19..2;r21x1;r21x21;c21x20|then=1 @0 c0x0|');
#endif
    end;

    [Test]
    procedure L_21_last_delcur_prev()
    begin
#if BC28PLUS and not BC29PLUS
        Cell(21, 'last', 'delcur', 'prev', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @20 r20x21;r20x20;c20x21|then=1 @20 r20x20;c20x20;r20x20;c20x21|');
#else
        Cell(21, 'last', 'delcur', 'prev', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @20 r20x21;r20x20;c20x21|then=1 @20 r20x20;c20x20;r20..19x20;r18..1x19..2;r20x1;r20x20;c20x21|');
#endif
    end;

    [Test]
    procedure L_19_last_delprev_prev()
    begin
#if BC28PLUS and not BC29PLUS
        Cell(19, 'last', 'delprev', 'prev', 'open=r1..19x0..18;r1x19;r1x1;c1x0|state=@19|move=1 @17 r19x19;c19x19;r17x19;r17x17;c17x18|then=1 @19 r19x17;r19x19;c19x17|');
#else
        Cell(19, 'last', 'delprev', 'prev', 'open=r1..19x0..18;r1x19;r1x1;c1x0|state=@19|move=1 @19 r19x19;c19x19;r19x19;r17x19;r16..1x17..2;r19x1;r19x19;c19x18|then=1 @0 c0x0|');
#endif
    end;

    [Test]
    procedure L_19_last_delcur_prev()
    begin
#if BC28PLUS and not BC29PLUS
        Cell(19, 'last', 'delcur', 'prev', 'open=r1..19x0..18;r1x19;r1x1;c1x0|state=@19|move=1 @18 r18x19;r18x18;c18x19|then=1 @18 r18x18;c18x18;r18x18;c18x19|');
#else
        Cell(19, 'last', 'delcur', 'prev', 'open=r1..19x0..18;r1x19;r1x1;c1x0|state=@19|move=1 @18 r18x19;r18x18;c18x19|then=1 @18 r18x18;c18x18;r18..17x18;r16..1x17..2;r18x1;r18x18;c18x19|');
#endif
    end;

    [Test]
    procedure L_21_open_del5_gkn()
    begin
#if BC28PLUS and not BC29PLUS
        Cell(21, 'open', 'del5', 'gkn', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@1|move=1 @21 r2x1;r2x2;c2x1;r3x2;r3x3;c3x2;r4x3;r4x4;c4x3;r4x4;c4x4;r4x4;c4x5;r6x4;r6x6;c6x4;r7x6;r7x7;c7x6;r8x7;r8x8;c8x7;r9x8;r9x9;c9x8;r10x9;r10x10;c10x9;r11x10;r11x11;c11x10;r12x11;r12x12;c12x11;r13x12;r13x13;c13x12;r14x13;r14x14;c14x13;r15x14;r15x15;c15x14;r16x15;r16x16;c16x15;r17x16;r17x17;c17x16;r18x17;r18x18;c18x17;r19x18;r19x19;c19x18;r20..21x19..20;r20x21;r20x20;c20x19;r21x20;r21x21;c21x20|then=1 @0 c0x0|');
#else
        Cell(21, 'open', 'del5', 'gkn', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@1|move=1 @21 r2x1;r2x2;c2x1;r3x2;r3x3;c3x2;r4x3;r4x4;c4x3;r4x4;c4x4;r4x4;r6x4;r7..21x6..20;r4x21;r3..1x4..2;r4x1;r4x4;c4x5;r6x4;r6x6;c6x4;r7x6;r7x7;c7x6;r8x7;r8x8;c8x7;r9x8;r9x9;c9x8;r10x9;r10x10;c10x9;r11x10;r11x11;c11x10;r12x11;r12x12;c12x11;r13x12;r13x13;c13x12;r14x13;r14x14;c14x13;r15x14;r15x15;c15x14;r16x15;r16x16;c16x15;r17x16;r17x17;c17x16;r18x17;r18x18;c18x17;r19x18;r19x19;c19x18;r20x19;r20x20;c20x19;r21x20;r21x21;c21x20|then=1 @0 c0x0|');
#endif
    end;

    [Test]
    procedure L_60_open_none_gkn()
    begin
        Cell(60, 'open', 'none', 'gkn', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@1|move=1 @60 r2x1;r2x2;c2x1;r3x2;r3x3;c3x2;r4x3;r4x4;c4x3;r5x4;r5x5;c5x4;r6x5;r6x6;c6x5;r7x6;r7x7;c7x6;r8x7;r8x8;c8x7;r9x8;r9x9;c9x8;r10x9;r10x10;c10x9;r11x10;r11x11;c11x10;r12x11;r12x12;c12x11;r13x12;r13x13;c13x12;r14x13;r14x14;c14x13;r15x14;r15x15;c15x14;r16x15;r16x16;c16x15;r17x16;r17x17;c17x16;r18x17;r18x18;c18x17;r19x18;r19x19;c19x18;r20..40x19..39;r20x40;r20x20;c20x19;r21x20;r21x21;c21x20;r22x21;r22x22;c22x21;r23x22;r23x23;c23x22;r24x23;r24x24;c24x23;r25x24;r25x25;c25x24;r26x25;r26x26;c26x25;r27x26;r27x27;c27x26;r28x27;r28x28;c28x27;r29x28;r29x29;c29x28;r30x29;r30x30;c30x29;r31x30;r31x31;c31x30;r32x31;r32x32;c32x31;r33x32;r33x33;c33x32;r34x33;r34x34;c34x33;r35x34;r35x35;c35x34;r36x35;r36x36;c36x35;r37x36;r37x37;c37x36;r38x37;r38x38;c38x37;r39x38;r39x39;c39x38;r40..60x39..59;r40x60;r40x40;c40x39;r41x40;r41x41;c41x40;r42x41;r42x42;c42x41;r43x42;r43x43;c43x42;r44x43;r44x44;c44x43;r45x44;r45x45;c45x44;r46x45;r46x46;c46x45;r47x46;r47x47;c47x46;r48x47;r48x48;c48x47;r49x48;r49x49;c49x48;r50x49;r50x50;c50x49;r51x50;r51x51;c51x50;r52x51;r52x52;c52x51;r53x52;r53x53;c53x52;r54x53;r54x54;c54x53;r55x54;r55x55;c55x54;r56x55;r56x56;c56x55;r57x56;r57x57;c57x56;r58x57;r58x58;c58x57;r59x58;r59x59;c59x58;r60x59;r60x59;r60x60;c60x59|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_60_open_delcur_gkn()
    begin
        Cell(60, 'open', 'delcur', 'gkn', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@1|move=1 @60 r2x1;r2x2;c2x1;r3x2;r3x3;c3x2;r4x3;r4x4;c4x3;r5x4;r5x5;c5x4;r6x5;r6x6;c6x5;r7x6;r7x7;c7x6;r8x7;r8x8;c8x7;r9x8;r9x9;c9x8;r10x9;r10x10;c10x9;r11x10;r11x11;c11x10;r12x11;r12x12;c12x11;r13x12;r13x13;c13x12;r14x13;r14x14;c14x13;r15x14;r15x15;c15x14;r16x15;r16x16;c16x15;r17x16;r17x17;c17x16;r18x17;r18x18;c18x17;r19x18;r19x19;c19x18;r20..40x19..39;r20x40;r20x20;c20x19;r21x20;r21x21;c21x20;r22x21;r22x22;c22x21;r23x22;r23x23;c23x22;r24x23;r24x24;c24x23;r25x24;r25x25;c25x24;r26x25;r26x26;c26x25;r27x26;r27x27;c27x26;r28x27;r28x28;c28x27;r29x28;r29x29;c29x28;r30x29;r30x30;c30x29;r31x30;r31x31;c31x30;r32x31;r32x32;c32x31;r33x32;r33x33;c33x32;r34x33;r34x34;c34x33;r35x34;r35x35;c35x34;r36x35;r36x36;c36x35;r37x36;r37x37;c37x36;r38x37;r38x38;c38x37;r39x38;r39x39;c39x38;r40..60x39..59;r40x60;r40x40;c40x39;r41x40;r41x41;c41x40;r42x41;r42x42;c42x41;r43x42;r43x43;c43x42;r44x43;r44x44;c44x43;r45x44;r45x45;c45x44;r46x45;r46x46;c46x45;r47x46;r47x47;c47x46;r48x47;r48x48;c48x47;r49x48;r49x49;c49x48;r50x49;r50x50;c50x49;r51x50;r51x51;c51x50;r52x51;r52x52;c52x51;r53x52;r53x53;c53x52;r54x53;r54x54;c54x53;r55x54;r55x55;c55x54;r56x55;r56x56;c56x55;r57x56;r57x57;c57x56;r58x57;r58x58;c58x57;r59x58;r59x59;c59x58;r60x59;r60x59;r60x60;c60x59|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_21_open_none_last()
    begin
        Cell(21, 'open', 'none', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@1|move=1 @21 r20x1;r21x20;c0x0;r21x0;r21x21;c21x1|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_41_open_del5_last()
    begin
        Cell(41, 'open', 'del5', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@1|move=1 @41 r20x1;r21..41x20..40;c0x0;r41x0;r41x41;c41x1|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_21_open_del5_last()
    begin
        Cell(21, 'open', 'del5', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@1|move=1 @21 r20x1;r21x20;c0x0;r21x0;r21x21;c21x1|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_21_open_delcur_last()
    begin
        Cell(21, 'open', 'delcur', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@1|move=1 @21 r20x1;r21x20;c0x0;r21x0;r21x21;c21x1|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_41_open_none_new()
    begin
        Cell(41, 'open', 'none', 'new', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@1|move=- @0 r20x1;r21..40x20..39;c0x0|then=0 @0|');
    end;

    [Test]
    procedure L_41_open_del5_new()
    begin
        Cell(41, 'open', 'del5', 'new', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@1|move=- @0 r20x1;r21..40x20..39;c0x0|then=0 @0|');
    end;

    [Test]
    procedure L_20_open_app_new()
    begin
        Cell(20, 'open', 'app', 'new', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@1|move=- @0 c0x0|then=0 @0|');
    end;

    [Test]
    procedure L_41_w20_del5_gkn()
    begin
#if BC28PLUS and not BC29PLUS
        Cell(41, 'w20', 'del5', 'gkn', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=1 @41 r1x20;r1x1;c1x20;r2x1;r2x2;c2x1;r3x2;r3x3;c3x2;r4x3;r4x4;c4x3;r4x4;c4x4;r4x4;c4x5;r6x4;r6x6;c6x4;r7x6;r7x7;c7x6;r8x7;r8x8;c8x7;r9x8;r9x9;c9x8;r10x9;r10x10;c10x9;r11x10;r11x11;c11x10;r12x11;r12x12;c12x11;r13x12;r13x13;c13x12;r14x13;r14x14;c14x13;r15x14;r15x15;c15x14;r16x15;r16x16;c16x15;r17x16;r17x17;c17x16;r18x17;r18x18;c18x17;r19x18;r19x19;c19x18;r20x19;r20x20;c20x19;r21x20;r21x21;c21x20;r22x21;r22x22;c22x21;r23x22;r23x23;c23x22;r24x23;r24x24;c24x23;r25x24;r25x25;c25x24;r26x25;r26x26;c26x25;r27x26;r27x27;c27x26;r28x27;r28x28;c28x27;r29x28;r29x29;c29x28;r30x29;r30x30;c30x29;r31x30;r31x31;c31x30;r32x31;r32x32;c32x31;r33x32;r33x33;c33x32;r34x33;r34x34;c34x33;r35x34;r35x35;c35x34;r36x35;r36x36;c36x35;r37x36;r37x37;c37x36;r38x37;r38x38;c38x37;r39x38;r39x39;c39x38;r40..41x39..40;r40x41;r40x40;c40x39;r41x40;r41x41;c41x40|then=1 @0 c0x0|');
#else
        Cell(41, 'w20', 'del5', 'gkn', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=1 @41 r1x20;r1x1;c1x20;r2x1;r2x2;c2x1;r3x2;r3x3;c3x2;r4x3;r4x4;c4x3;r4x4;c4x4;r4x4;r6x4;r7..24x6..23;r4x24;r3..1x4..2;r4x1;r4x4;c4x5;r6x4;r6x6;c6x4;r7x6;r7x7;c7x6;r8x7;r8x8;c8x7;r9x8;r9x9;c9x8;r10x9;r10x10;c10x9;r11x10;r11x11;c11x10;r12x11;r12x12;c12x11;r13x12;r13x13;c13x12;r14x13;r14x14;c14x13;r15x14;r15x15;c15x14;r16x15;r16x16;c16x15;r17x16;r17x17;c17x16;r18x17;r18x18;c18x17;r19x18;r19x19;c19x18;r20x19;r20x20;c20x19;r21x20;r21x21;c21x20;r22x21;r22x22;c22x21;r23x22;r23x23;c23x22;r24..41x23..40;r24x41;r24x24;c24x23;r25x24;r25x25;c25x24;r26x25;r26x26;c26x25;r27x26;r27x27;c27x26;r28x27;r28x28;c28x27;r29x28;r29x29;c29x28;r30x29;r30x30;c30x29;r31x30;r31x31;c31x30;r32x31;r32x32;c32x31;r33x32;r33x33;c33x32;r34x33;r34x34;c34x33;r35x34;r35x35;c35x34;r36x35;r36x36;c36x35;r37x36;r37x37;c37x36;r38x37;r38x38;c38x37;r39x38;r39x39;c39x38;r40x39;r40x40;c40x39;r41x40;r41x41;c41x40|then=1 @0 c0x0|');
#endif
    end;

    [Test]
    procedure L_41_w20_delprev_gkn()
    begin
#if BC28PLUS and not BC29PLUS
        Cell(41, 'w20', 'delprev', 'gkn', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=1 @41 r1x20;r1x1;c1x20;r2x1;r2x2;c2x1;r3x2;r3x3;c3x2;r4x3;r4x4;c4x3;r5x4;r5x5;c5x4;r6x5;r6x6;c6x5;r7x6;r7x7;c7x6;r8x7;r8x8;c8x7;r9x8;r9x9;c9x8;r10x9;r10x10;c10x9;r11x10;r11x11;c11x10;r12x11;r12x12;c12x11;r13x12;r13x13;c13x12;r14x13;r14x14;c14x13;r15x14;r15x15;c15x14;r16x15;r16x16;c16x15;r17x16;r17x17;c17x16;r18x17;r18x18;c18x17;r18x18;c18x18;r18x18;c18x19;r20x18;r20x20;c20x18;r21x20;r21x21;c21x20;r22x21;r22x22;c22x21;r23x22;r23x23;c23x22;r24x23;r24x24;c24x23;r25x24;r25x25;c25x24;r26x25;r26x26;c26x25;r27x26;r27x27;c27x26;r28x27;r28x28;c28x27;r29x28;r29x29;c29x28;r30x29;r30x30;c30x29;r31x30;r31x31;c31x30;r32x31;r32x32;c32x31;r33x32;r33x33;c33x32;r34x33;r34x34;c34x33;r35x34;r35x35;c35x34;r36x35;r36x36;c36x35;r37x36;r37x37;c37x36;r38x37;r38x38;c38x37;r39x38;r39x39;c39x38;r40..41x39..40;r40x41;r40x40;c40x39;r41x40;r41x41;c41x40|then=1 @0 c0x0|');
#else
        Cell(41, 'w20', 'delprev', 'gkn', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=1 @41 r1x20;r1x1;c1x20;r2x1;r2x2;c2x1;r3x2;r3x3;c3x2;r4x3;r4x4;c4x3;r5x4;r5x5;c5x4;r6x5;r6x6;c6x5;r7x6;r7x7;c7x6;r8x7;r8x8;c8x7;r9x8;r9x9;c9x8;r10x9;r10x10;c10x9;r11x10;r11x11;c11x10;r12x11;r12x12;c12x11;r13x12;r13x13;c13x12;r14x13;r14x14;c14x13;r15x14;r15x15;c15x14;r16x15;r16x16;c16x15;r17x16;r17x17;c17x16;r18x17;r18x18;c18x17;r18x18;c18x18;r18x18;r20x18;r21..38x20..37;r18x38;r17..1x18..2;r18x1;r18x18;c18x19;r20x18;r20x20;c20x18;r21x20;r21x21;c21x20;r22x21;r22x22;c22x21;r23x22;r23x23;c23x22;r24x23;r24x24;c24x23;r25x24;r25x25;c25x24;r26x25;r26x26;c26x25;r27x26;r27x27;c27x26;r28x27;r28x28;c28x27;r29x28;r29x29;c29x28;r30x29;r30x30;c30x29;r31x30;r31x31;c31x30;r32x31;r32x32;c32x31;r33x32;r33x33;c33x32;r34x33;r34x34;c34x33;r35x34;r35x35;c35x34;r36x35;r36x36;c36x35;r37x36;r37x37;c37x36;r38..41x37..40;r38x41;r38x38;c38x37;r39x38;r39x39;c39x38;r40x39;r40x40;c40x39;r41x40;r41x41;c41x40|then=1 @0 c0x0|');
#endif
    end;

    [Test]
    procedure L_60_w20_none_gkn()
    begin
        Cell(60, 'w20', 'none', 'gkn', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=1 @60 r1x20;r1x1;c1x20;r2x1;r2x2;c2x1;r3x2;r3x3;c3x2;r4x3;r4x4;c4x3;r5x4;r5x5;c5x4;r6x5;r6x6;c6x5;r7x6;r7x7;c7x6;r8x7;r8x8;c8x7;r9x8;r9x9;c9x8;r10x9;r10x10;c10x9;r11x10;r11x11;c11x10;r12x11;r12x12;c12x11;r13x12;r13x13;c13x12;r14x13;r14x14;c14x13;r15x14;r15x15;c15x14;r16x15;r16x16;c16x15;r17x16;r17x17;c17x16;r18x17;r18x18;c18x17;r19x18;r19x19;c19x18;r20x19;r20x20;c20x19;r21x20;r21x21;c21x20;r22x21;r22x22;c22x21;r23x22;r23x23;c23x22;r24x23;r24x24;c24x23;r25x24;r25x25;c25x24;r26x25;r26x26;c26x25;r27x26;r27x27;c27x26;r28x27;r28x28;c28x27;r29x28;r29x29;c29x28;r30x29;r30x30;c30x29;r31x30;r31x31;c31x30;r32x31;r32x32;c32x31;r33x32;r33x33;c33x32;r34x33;r34x34;c34x33;r35x34;r35x35;c35x34;r36x35;r36x36;c36x35;r37x36;r37x37;c37x36;r38x37;r38x38;c38x37;r39x38;r39x39;c39x38;r40..60x39..59;r40x60;r40x40;c40x39;r41x40;r41x41;c41x40;r42x41;r42x42;c42x41;r43x42;r43x43;c43x42;r44x43;r44x44;c44x43;r45x44;r45x45;c45x44;r46x45;r46x46;c46x45;r47x46;r47x47;c47x46;r48x47;r48x48;c48x47;r49x48;r49x49;c49x48;r50x49;r50x50;c50x49;r51x50;r51x51;c51x50;r52x51;r52x52;c52x51;r53x52;r53x53;c53x52;r54x53;r54x54;c54x53;r55x54;r55x55;c55x54;r56x55;r56x56;c56x55;r57x56;r57x57;c57x56;r58x57;r58x58;c58x57;r59x58;r59x59;c59x58;r60x59;r60x59;r60x60;c60x59|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_60_w20_ins_gkn()
    begin
        Cell(60, 'w20', 'ins', 'gkn', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=1 @60 r1x20;r1x1;c1x20;r2x1;r2x2;c2x1;r3x2;r3x3;c3x2;r4x3;r4x4;c4x3;r5x4;r5x5;c5x4;r6x5;r6x6;c6x5;r7x6;r7x7;c7x6;r8x7;r8x8;c8x7;r9x8;r9x9;c9x8;r10x9;r10x10;c10x9;r11x10;r11x11;c11x10;r12x11;r12x12;c12x11;r13x12;r13x13;c13x12;r14x13;r14x14;c14x13;r15x14;r15x15;c15x14;r16x15;r16x16;c16x15;r17x16;r17x17;c17x16;r18x17;r18x18;c18x17;r19x18;r19x19;c19x18;r20x19;r20x20;c20x19;r21x20;r21x21;c21x20;r22x21;r22x22;c22x21;r23x22;r23x23;c23x22;r24x23;r24x24;c24x23;r25x24;r25x25;c25x24;r26x25;r26x26;c26x25;r27x26;r27x27;c27x26;r28x27;r28x28;c28x27;r29x28;r29x29;c29x28;r30x29;r30x30;c30x29;r31x30;r31x31;c31x30;r32x31;r32x32;c32x31;r33x32;r33x33;c33x32;r34x33;r34x34;c34x33;r35x34;r35x35;c35x34;r36x35;r36x36;c36x35;r37x36;r37x37;c37x36;r38x37;r38x38;c38x37;r39x38;r39x39;c39x38;r40..60x39..59;r40x60;r40x40;c40x39;r41x40;r41x41;c41x40;r42x41;r42x42;c42x41;r43x42;r43x43;c43x42;r44x43;r44x44;c44x43;r45x44;r45x45;c45x44;r46x45;r46x46;c46x45;r47x46;r47x47;c47x46;r48x47;r48x48;c48x47;r49x48;r49x49;c49x48;r50x49;r50x50;c50x49;r51x50;r51x51;c51x50;r52x51;r52x52;c52x51;r53x52;r53x53;c53x52;r54x53;r54x54;c54x53;r55x54;r55x55;c55x54;r56x55;r56x56;c56x55;r57x56;r57x57;c57x56;r58x57;r58x58;c58x57;r59x58;r59x59;c59x58;r60x59;r60x59;r60x60;c60x59|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_20_w20_delcur_last()
    begin
#if BC28PLUS and not BC29PLUS
        Cell(20, 'w20', 'delcur', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=1 @19 c0x0;r19x0;r19x19;c19x20|then=1 @0 c0x0|');
#else
        Cell(20, 'w20', 'delcur', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=1 @1 c0x0;r1..19x0..18;r1x19;r1x1;c1x20|then=1 @2 r2x1;r2x2;c2x1|');
#endif
    end;

    [Test]
    procedure L_21_w20_none_last()
    begin
        Cell(21, 'w20', 'none', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=1 @21 c0x0;r21x0;r21x21;c21x20|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_21_w20_del5_last()
    begin
        Cell(21, 'w20', 'del5', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=1 @21 c0x0;r21x0;r21x21;c21x20|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_21_w20_app_last()
    begin
        Cell(21, 'w20', 'app', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=1 @21 c0x0;r21x0;r21x21;c21x20|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_20_w20_app_next()
    begin
        Cell(20, 'w20', 'app', 'next', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=1 @0 c0x0|then=0 @0|');
    end;

    [Test]
    procedure L_21_w20_app_next()
    begin
        Cell(21, 'w20', 'app', 'next', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=1 @21 r21x20;r21x21;c21x20|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_21_w20_delprev_prev()
    begin
#if BC28PLUS and not BC29PLUS
        Cell(21, 'w20', 'delprev', 'prev', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=1 @18 r20x20;c20x20;r18x20;r18x18;c18x19|then=1 @20 r20x18;r20x20;c20x18|');
#else
        Cell(21, 'w20', 'delprev', 'prev', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=1 @20 r20x20;c20x20;r20..21x20;r20x21;r18x20;r17..1x18..2;r20x1;r20x20;c20x19|then=1 @21 r21x20;r21x21;c21x20|');
#endif
    end;

    [Test]
    procedure L_21_w20_delcur_prev()
    begin
#if BC28PLUS and not BC29PLUS
        Cell(21, 'w20', 'delcur', 'prev', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=1 @19 r19x20;r19x19;c19x20|then=1 @19 r19x19;c19x19;r19x19;c19x20|');
#else
        Cell(21, 'w20', 'delcur', 'prev', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=1 @19 r19x20;r19x19;c19x20|then=1 @19 r19x19;c19x19;r19x19;r21x19;r19x21;r18..1x19..2;r19x1;r19x19;c19x20|');
#endif
    end;

    [Test]
    procedure L_41_w21_del5_gkn()
    begin
#if BC28PLUS and not BC29PLUS
        Cell(41, 'w21', 'del5', 'gkn', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @41 r1x21;r1x1;c1x21;r2x1;r2x2;c2x1;r3x2;r3x3;c3x2;r4x3;r4x4;c4x3;r4x4;c4x4;r4x4;c4x5;r6x4;r6x6;c6x4;r7x6;r7x7;c7x6;r8x7;r8x8;c8x7;r9x8;r9x9;c9x8;r10x9;r10x10;c10x9;r11x10;r11x11;c11x10;r12x11;r12x12;c12x11;r13x12;r13x13;c13x12;r14x13;r14x14;c14x13;r15x14;r15x15;c15x14;r16x15;r16x16;c16x15;r17x16;r17x17;c17x16;r18x17;r18x18;c18x17;r19x18;r19x19;c19x18;r20x19;r20x20;c20x19;r21x20;r21x21;c21x20;r22x21;r22x22;c22x21;r23x22;r23x23;c23x22;r24x23;r24x24;c24x23;r25x24;r25x25;c25x24;r26x25;r26x26;c26x25;r27x26;r27x27;c27x26;r28x27;r28x28;c28x27;r29x28;r29x29;c29x28;r30x29;r30x30;c30x29;r31x30;r31x31;c31x30;r32x31;r32x32;c32x31;r33x32;r33x33;c33x32;r34x33;r34x34;c34x33;r35x34;r35x35;c35x34;r36x35;r36x36;c36x35;r37x36;r37x37;c37x36;r38x37;r38x38;c38x37;r39x38;r39x39;c39x38;r40..41x39..40;r40x41;r40x40;c40x39;r41x40;r41x41;c41x40|then=1 @0 c0x0|');
#else
        Cell(41, 'w21', 'del5', 'gkn', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @41 r1x21;r1x1;c1x21;r2x1;r2x2;c2x1;r3x2;r3x3;c3x2;r4x3;r4x4;c4x3;r4x4;c4x4;r4x4;r6x4;r7..24x6..23;r4x24;r3..1x4..2;r4x1;r4x4;c4x5;r6x4;r6x6;c6x4;r7x6;r7x7;c7x6;r8x7;r8x8;c8x7;r9x8;r9x9;c9x8;r10x9;r10x10;c10x9;r11x10;r11x11;c11x10;r12x11;r12x12;c12x11;r13x12;r13x13;c13x12;r14x13;r14x14;c14x13;r15x14;r15x15;c15x14;r16x15;r16x16;c16x15;r17x16;r17x17;c17x16;r18x17;r18x18;c18x17;r19x18;r19x19;c19x18;r20x19;r20x20;c20x19;r21x20;r21x21;c21x20;r22x21;r22x22;c22x21;r23x22;r23x23;c23x22;r24..41x23..40;r24x41;r24x24;c24x23;r25x24;r25x25;c25x24;r26x25;r26x26;c26x25;r27x26;r27x27;c27x26;r28x27;r28x28;c28x27;r29x28;r29x29;c29x28;r30x29;r30x30;c30x29;r31x30;r31x31;c31x30;r32x31;r32x32;c32x31;r33x32;r33x33;c33x32;r34x33;r34x34;c34x33;r35x34;r35x35;c35x34;r36x35;r36x36;c36x35;r37x36;r37x37;c37x36;r38x37;r38x38;c38x37;r39x38;r39x39;c39x38;r40x39;r40x40;c40x39;r41x40;r41x41;c41x40|then=1 @0 c0x0|');
#endif
    end;

    [Test]
    procedure L_41_w21_delprev_gkn()
    begin
#if BC28PLUS and not BC29PLUS
        Cell(41, 'w21', 'delprev', 'gkn', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @41 r1x21;r1x1;c1x21;r2x1;r2x2;c2x1;r3x2;r3x3;c3x2;r4x3;r4x4;c4x3;r5x4;r5x5;c5x4;r6x5;r6x6;c6x5;r7x6;r7x7;c7x6;r8x7;r8x8;c8x7;r9x8;r9x9;c9x8;r10x9;r10x10;c10x9;r11x10;r11x11;c11x10;r12x11;r12x12;c12x11;r13x12;r13x13;c13x12;r14x13;r14x14;c14x13;r15x14;r15x15;c15x14;r16x15;r16x16;c16x15;r17x16;r17x17;c17x16;r18x17;r18x18;c18x17;r19x18;r19x19;c19x18;r19x19;c19x19;r19x19;c19x20;r21x19;r21x21;c21x19;r22x21;r22x22;c22x21;r23x22;r23x23;c23x22;r24x23;r24x24;c24x23;r25x24;r25x25;c25x24;r26x25;r26x26;c26x25;r27x26;r27x27;c27x26;r28x27;r28x28;c28x27;r29x28;r29x29;c29x28;r30x29;r30x30;c30x29;r31x30;r31x31;c31x30;r32x31;r32x32;c32x31;r33x32;r33x33;c33x32;r34x33;r34x34;c34x33;r35x34;r35x35;c35x34;r36x35;r36x36;c36x35;r37x36;r37x37;c37x36;r38x37;r38x38;c38x37;r39x38;r39x39;c39x38;r40..41x39..40;r40x41;r40x40;c40x39;r41x40;r41x41;c41x40|then=1 @0 c0x0|');
#else
        Cell(41, 'w21', 'delprev', 'gkn', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @41 r1x21;r1x1;c1x21;r2x1;r2x2;c2x1;r3x2;r3x3;c3x2;r4x3;r4x4;c4x3;r5x4;r5x5;c5x4;r6x5;r6x6;c6x5;r7x6;r7x7;c7x6;r8x7;r8x8;c8x7;r9x8;r9x9;c9x8;r10x9;r10x10;c10x9;r11x10;r11x11;c11x10;r12x11;r12x12;c12x11;r13x12;r13x13;c13x12;r14x13;r14x14;c14x13;r15x14;r15x15;c15x14;r16x15;r16x16;c16x15;r17x16;r17x17;c17x16;r18x17;r18x18;c18x17;r19x18;r19x19;c19x18;r19x19;c19x19;r19x19;r21x19;r22..39x21..38;r19x39;r18..1x19..2;r19x1;r19x19;c19x20;r21x19;r21x21;c21x19;r22x21;r22x22;c22x21;r23x22;r23x23;c23x22;r24x23;r24x24;c24x23;r25x24;r25x25;c25x24;r26x25;r26x26;c26x25;r27x26;r27x27;c27x26;r28x27;r28x28;c28x27;r29x28;r29x29;c29x28;r30x29;r30x30;c30x29;r31x30;r31x31;c31x30;r32x31;r32x32;c32x31;r33x32;r33x33;c33x32;r34x33;r34x34;c34x33;r35x34;r35x35;c35x34;r36x35;r36x36;c36x35;r37x36;r37x37;c37x36;r38x37;r38x38;c38x37;r39..41x38..40;r39x41;r39x39;c39x38;r40x39;r40x40;c40x39;r41x40;r41x41;c41x40|then=1 @0 c0x0|');
#endif
    end;

    [Test]
    procedure L_60_w21_none_gkn()
    begin
        Cell(60, 'w21', 'none', 'gkn', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @60 r1x21;r1x1;c1x21;r2x1;r2x2;c2x1;r3x2;r3x3;c3x2;r4x3;r4x4;c4x3;r5x4;r5x5;c5x4;r6x5;r6x6;c6x5;r7x6;r7x7;c7x6;r8x7;r8x8;c8x7;r9x8;r9x9;c9x8;r10x9;r10x10;c10x9;r11x10;r11x11;c11x10;r12x11;r12x12;c12x11;r13x12;r13x13;c13x12;r14x13;r14x14;c14x13;r15x14;r15x15;c15x14;r16x15;r16x16;c16x15;r17x16;r17x17;c17x16;r18x17;r18x18;c18x17;r19x18;r19x19;c19x18;r20x19;r20x20;c20x19;r21x20;r21x21;c21x20;r22x21;r22x22;c22x21;r23x22;r23x23;c23x22;r24x23;r24x24;c24x23;r25x24;r25x25;c25x24;r26x25;r26x26;c26x25;r27x26;r27x27;c27x26;r28x27;r28x28;c28x27;r29x28;r29x29;c29x28;r30x29;r30x30;c30x29;r31x30;r31x31;c31x30;r32x31;r32x32;c32x31;r33x32;r33x33;c33x32;r34x33;r34x34;c34x33;r35x34;r35x35;c35x34;r36x35;r36x36;c36x35;r37x36;r37x37;c37x36;r38x37;r38x38;c38x37;r39x38;r39x39;c39x38;r40..60x39..59;r40x60;r40x40;c40x39;r41x40;r41x41;c41x40;r42x41;r42x42;c42x41;r43x42;r43x43;c43x42;r44x43;r44x44;c44x43;r45x44;r45x45;c45x44;r46x45;r46x46;c46x45;r47x46;r47x47;c47x46;r48x47;r48x48;c48x47;r49x48;r49x49;c49x48;r50x49;r50x50;c50x49;r51x50;r51x51;c51x50;r52x51;r52x52;c52x51;r53x52;r53x53;c53x52;r54x53;r54x54;c54x53;r55x54;r55x55;c55x54;r56x55;r56x56;c56x55;r57x56;r57x57;c57x56;r58x57;r58x58;c58x57;r59x58;r59x59;c59x58;r60x59;r60x59;r60x60;c60x59|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_60_w21_ins_gkn()
    begin
        Cell(60, 'w21', 'ins', 'gkn', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @60 r1x21;r1x1;c1x21;r2x1;r2x2;c2x1;r3x2;r3x3;c3x2;r4x3;r4x4;c4x3;r5x4;r5x5;c5x4;r6x5;r6x6;c6x5;r7x6;r7x7;c7x6;r8x7;r8x8;c8x7;r9x8;r9x9;c9x8;r10x9;r10x10;c10x9;r11x10;r11x11;c11x10;r12x11;r12x12;c12x11;r13x12;r13x13;c13x12;r14x13;r14x14;c14x13;r15x14;r15x15;c15x14;r16x15;r16x16;c16x15;r17x16;r17x17;c17x16;r18x17;r18x18;c18x17;r19x18;r19x19;c19x18;r20x19;r20x20;c20x19;r21x20;r21x21;c21x20;r22x21;r22x22;c22x21;r23x22;r23x23;c23x22;r24x23;r24x24;c24x23;r25x24;r25x25;c25x24;r26x25;r26x26;c26x25;r27x26;r27x27;c27x26;r28x27;r28x28;c28x27;r29x28;r29x29;c29x28;r30x29;r30x30;c30x29;r31x30;r31x31;c31x30;r32x31;r32x32;c32x31;r33x32;r33x33;c33x32;r34x33;r34x34;c34x33;r35x34;r35x35;c35x34;r36x35;r36x36;c36x35;r37x36;r37x37;c37x36;r38x37;r38x38;c38x37;r39x38;r39x39;c39x38;r40..60x39..59;r40x60;r40x40;c40x39;r41x40;r41x41;c41x40;r42x41;r42x42;c42x41;r43x42;r43x43;c43x42;r44x43;r44x44;c44x43;r45x44;r45x45;c45x44;r46x45;r46x46;c46x45;r47x46;r47x47;c47x46;r48x47;r48x48;c48x47;r49x48;r49x49;c49x48;r50x49;r50x50;c50x49;r51x50;r51x51;c51x50;r52x51;r52x52;c52x51;r53x52;r53x53;c53x52;r54x53;r54x54;c54x53;r55x54;r55x55;c55x54;r56x55;r56x56;c56x55;r57x56;r57x57;c57x56;r58x57;r58x58;c58x57;r59x58;r59x59;c59x58;r60x59;r60x59;r60x60;c60x59|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_21_w21_delcur_last()
    begin
#if BC28PLUS and not BC29PLUS
        Cell(21, 'w21', 'delcur', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @20 c0x0;r20x0;r20x20;c20x21|then=1 @0 c0x0|');
#else
        Cell(21, 'w21', 'delcur', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @1 c0x0;r1..20x0..19;r1x20;r1x1;c1x21|then=1 @2 r2x1;r2x2;c2x1|');
#endif
    end;

    [Test]
    procedure L_21_w21_none_last()
    begin
        Cell(21, 'w21', 'none', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @21 c0x0;r21x0;r21x21;c21x21|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_21_w21_del5_last()
    begin
        Cell(21, 'w21', 'del5', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @21 c0x0;r21x0;r21x21;c21x21|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_21_w21_app_last()
    begin
        Cell(21, 'w21', 'app', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @21 c0x0;r21x0;r21x21;c21x21|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_21_w21_app_next()
    begin
        Cell(21, 'w21', 'app', 'next', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @0 c0x0|then=0 @0|');
    end;

    [Test]
    procedure L_21_w21_delprev_prev()
    begin
#if BC28PLUS and not BC29PLUS
        Cell(21, 'w21', 'delprev', 'prev', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @19 r21x21;c21x21;r19x21;r19x19;c19x20|then=1 @21 r21x19;r21x21;c21x19|');
#else
        Cell(21, 'w21', 'delprev', 'prev', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @21 r21x21;c21x21;r21x21;r19x21;r18..1x19..2;r21x1;r21x21;c21x20|then=1 @0 c0x0|');
#endif
    end;

    [Test]
    procedure L_21_w21_delcur_prev()
    begin
#if BC28PLUS and not BC29PLUS
        Cell(21, 'w21', 'delcur', 'prev', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @20 r20x21;r20x20;c20x21|then=1 @20 r20x20;c20x20;r20x20;c20x21|');
#else
        Cell(21, 'w21', 'delcur', 'prev', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @20 r20x21;r20x20;c20x21|then=1 @20 r20x20;c20x20;r20..19x20;r18..1x19..2;r20x1;r20x20;c20x21|');
#endif
    end;

    [Test]
    procedure L_40_w40_delcur_last()
    begin
#if BC28PLUS and not BC29PLUS
        Cell(40, 'w40', 'delcur', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@40|move=1 @39 c0x0;r39x0;r39x39;c39x40|then=1 @0 c0x0|');
#else
        Cell(40, 'w40', 'delcur', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@40|move=1 @1 c0x0;r1..20x0..19;r1x20;r20x1;r21..39x20..38;r1x39;r1x1;c1x40|then=1 @2 r2x1;r2x2;c2x1|');
#endif
    end;

    [Test]
    procedure L_41_w40_none_last()
    begin
        Cell(41, 'w40', 'none', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@40|move=1 @41 c0x0;r41x0;r41x41;c41x40|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_41_w40_del5_last()
    begin
        Cell(41, 'w40', 'del5', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@40|move=1 @41 c0x0;r41x0;r41x41;c41x40|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_41_w40_app_last()
    begin
        Cell(41, 'w40', 'app', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@40|move=1 @41 c0x0;r41x0;r41x41;c41x40|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_40_w40_app_next()
    begin
        Cell(40, 'w40', 'app', 'next', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@40|move=1 @0 c0x0|then=0 @0|');
    end;

    [Test]
    procedure L_41_w40_app_next()
    begin
        Cell(41, 'w40', 'app', 'next', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@40|move=1 @41 r41x40;r41x41;c41x40|then=1 @0 c0x0|');
    end;

    [Test]
    procedure L_41_w40_delprev_prev()
    begin
#if BC28PLUS and not BC29PLUS
        Cell(41, 'w40', 'delprev', 'prev', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@40|move=1 @38 r40x40;c40x40;r38x40;r38x38;c38x39|then=1 @40 r40x38;r40x40;c40x38|');
#else
        Cell(41, 'w40', 'delprev', 'prev', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@40|move=1 @40 r40x40;c40x40;r40..41x40;r40x41;r38x40;r37..19x38..20;r40x19;r19x40;r18..1x19..2;r40x1;r40x40;c40x39|then=1 @41 r41x40;r41x41;c41x40|');
#endif
    end;

    [Test]
    procedure L_41_w40_delcur_prev()
    begin
#if BC28PLUS and not BC29PLUS
        Cell(41, 'w40', 'delcur', 'prev', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@40|move=1 @39 r39x40;r39x39;c39x40|then=1 @39 r39x39;c39x39;r39x39;c39x40|');
#else
        Cell(41, 'w40', 'delcur', 'prev', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@40|move=1 @39 r39x40;r39x39;c39x40|then=1 @39 r39x39;c39x39;r39x39;r41x39;r39x41;r38..19x39..20;r39x19;r19x39;r18..1x19..2;r39x1;r39x39;c39x40|');
#endif
    end;

    [Test]
    procedure L_60_w21_none_first()
    begin
        Cell(60, 'w21', 'none', 'first', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @1 r1x21;r1x1;c1x21|then=1 @2 r2x1;r2x2;c2x1|');
    end;

    [Test]
    procedure L_60_w40_none_first()
    begin
        Cell(60, 'w40', 'none', 'first', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@40|move=1 @1 r1x40;r1x1;c1x40|then=1 @2 r2x1;r2x2;c2x1|');
    end;

    [Test]
    procedure L_60_w40_none_new()
    begin
        Cell(60, 'w40', 'none', 'new', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@40|move=- @0 c0x0|then=0 @0|');
    end;
}

codeunit 87002 "MV LN"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT MV Trace LN";
        Observer: Codeunit "Probe Observer";
        Got: Text;

    local procedure Obs(Name: Text; V: Text)
    begin
        Got += Name + '=' + V.TrimEnd() + '|';
    end;

    local procedure Ins(No: Integer)
    var
        Line: Record "LT MV Line";
    begin
        Line."Head No." := 'H2';
        Line."No." := No;
        Line.Val := 'OLD';
        Line.Insert();
    end;

    local procedure Del(No: Integer)
    var
        Line: Record "LT MV Line";
    begin
        Line.Get('H2', No);
        Line.Delete();
    end;

    local procedure Stand(var Pg: TestPage "LT MV List New"): Text
    var
        T: Text;
    begin
        if not TryStand(Pg, T) then
            exit('ERR ' + GetLastErrorText());
        exit(T);
    end;

    [TryFunction]
    local procedure TryStand(var Pg: TestPage "LT MV List New"; var T: Text)
    var
        I: Integer;
    begin
        T := Pg."No.".Value();
        if Evaluate(I, T) then
            T := Format(I / 10, 0, 9);
    end;

    [TryFunction]
    local procedure TryMove(var Pg: TestPage "LT MV List New"; Move: Text; N: Integer; var Ret: Text)
    begin
        Ret := '-';
        case Move of
            'first':
                Ret := Format(Pg.First(), 0, 2);
            'next':
                Ret := Format(Pg.Next(), 0, 2);
            'prev':
                Ret := Format(Pg.Previous(), 0, 2);
            'last':
                Ret := Format(Pg.Last(), 0, 2);
            'gkh':
                Ret := Format(Pg.GoToKey('H2', 30), 0, 2);
            'gkn':
                Ret := Format(Pg.GoToKey('H2', N * 10), 0, 2);
            'new', 'newt':
                Pg.New();
        end;
    end;

    local procedure Act(var Pg: TestPage "LT MV List New"; Move: Text; N: Integer; Name: Text)
    var
        Ret: Text;
    begin
        if not TryMove(Pg, Move, N, Ret) then
            Ret := 'ERR ' + GetLastErrorText();
        Obs(Name, Ret + ' @' + Stand(Pg) + ' ' + Log.Take());
    end;

    local procedure Cell(N: Integer; State: Text; Change: Text; Move: Text; Expected: Text)
    var
        Line: Record "LT MV Line";
        Pg: TestPage "LT MV List New";
        I: Integer;
        Cur: Integer;
    begin
        Got := '';
        Line.DeleteAll();
        for I := 1 to N do
            Ins(I * 10);
        Commit();
        Log.Take();
        Pg.OpenEdit();
        Obs('open', Log.Take());
        Cur := 1;
        case State of
            'w20':
                Cur := 20;
            'w21':
                Cur := 21;
            'w40':
                Cur := 40;
        end;
        for I := 2 to Cur do
            Pg.Next();
        if State = 'last' then begin
            Pg.Last();
            Cur := N;
        end;
        Obs('state', '@' + Stand(Pg));
        Log.Take();
        case Change of
            'del5':
                Del(50);
            'delprev':
                Del((Cur - 1) * 10);
            'delcur':
                Del(Cur * 10);
            'app':
                Ins((N + 1) * 10);
            'ins':
                Ins(105);
        end;
        Commit();
        Act(Pg, Move, N, 'move');
        Act(Pg, 'next', N, 'then');
        Observer.Observe('cell', Got);
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    [Test]
    procedure L_20_last_none_newt()
    begin
        Cell(20, 'last', 'none', 'newt', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=- @0 n+0x20;c0x0|then=0 @0|');
    end;

    [Test]
    procedure L_20_last_del5_newt()
    begin
        Cell(20, 'last', 'del5', 'newt', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=- @0 n+0x20;c0x0|then=0 @0|');
    end;

    [Test]
    procedure L_21_last_delcur_newt()
    begin
        Cell(21, 'last', 'delcur', 'newt', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=- @0 n+0x20;c0x0|then=0 @0|');
    end;

    [Test]
    procedure L_21_last_app_newt()
    begin
        Cell(21, 'last', 'app', 'newt', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=- @0 n+0x22;c0x0|then=0 @0|');
    end;

    [Test]
    procedure L_41_open_none_newt()
    begin
        Cell(41, 'open', 'none', 'newt', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@1|move=- @0 r20x1;r21..40x20..39;n+0x41;c0x0|then=0 @0|');
    end;

    [Test]
    procedure L_41_open_del5_newt()
    begin
        Cell(41, 'open', 'del5', 'newt', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@1|move=- @0 r20x1;r21..40x20..39;n+0x41;c0x0|then=0 @0|');
    end;

    [Test]
    procedure L_19_open_app_newt()
    begin
        Cell(19, 'open', 'app', 'newt', 'open=r1..19x0..18;r1x19;r1x1;c1x0|state=@1|move=- @0 n+0x20;c0x0|then=0 @0|');
    end;

    [Test]
    procedure L_41_w20_none_newt()
    begin
        Cell(41, 'w20', 'none', 'newt', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=- @0 n+0x41;c0x0|then=0 @0|');
    end;

    [Test]
    procedure L_41_w20_del5_newt()
    begin
        Cell(41, 'w20', 'del5', 'newt', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=- @0 n+0x41;c0x0|then=0 @0|');
    end;

    [Test]
    procedure L_21_w20_none_newt()
    begin
        Cell(21, 'w20', 'none', 'newt', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=- @0 n+0x21;c0x0|then=0 @0|');
    end;

    [Test]
    procedure L_21_w20_del5_newt()
    begin
        Cell(21, 'w20', 'del5', 'newt', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=- @0 n+0x21;c0x0|then=0 @0|');
    end;

    [Test]
    procedure L_41_w21_none_newt()
    begin
        Cell(41, 'w21', 'none', 'newt', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=- @0 n+0x41;c0x0|then=0 @0|');
    end;

    [Test]
    procedure L_41_w21_del5_newt()
    begin
        Cell(41, 'w21', 'del5', 'newt', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=- @0 n+0x41;c0x0|then=0 @0|');
    end;

    [Test]
    procedure L_41_w40_none_newt()
    begin
        Cell(41, 'w40', 'none', 'newt', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@40|move=- @0 n+0x41;c0x0|then=0 @0|');
    end;

    [Test]
    procedure L_41_w40_del5_newt()
    begin
        Cell(41, 'w40', 'del5', 'newt', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@40|move=- @0 n+0x41;c0x0|then=0 @0|');
    end;
}

codeunit 87003 "MV P"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT MV Trace P";
        Observer: Codeunit "Probe Observer";
        Got: Text;

    local procedure Obs(Name: Text; V: Text)
    begin
        Got += Name + '=' + V.TrimEnd() + '|';
    end;

    local procedure Ins(No: Integer)
    var
        Line: Record "LT MV Line";
    begin
        Line."Head No." := 'H2';
        Line."No." := No;
        Line.Val := 'OLD';
        Line.Insert();
    end;

    local procedure Del(No: Integer)
    var
        Line: Record "LT MV Line";
    begin
        Line.Get('H2', No);
        Line.Delete();
    end;

    local procedure Stand(var Pg: TestPage "LT MV Part"): Text
    var
        T: Text;
    begin
        if not TryStand(Pg, T) then
            exit('ERR ' + GetLastErrorText());
        exit(T);
    end;

    [TryFunction]
    local procedure TryStand(var Pg: TestPage "LT MV Part"; var T: Text)
    var
        I: Integer;
    begin
        T := Pg."No.".Value();
        if Evaluate(I, T) then
            T := Format(I / 10, 0, 9);
    end;

    [TryFunction]
    local procedure TryMove(var Pg: TestPage "LT MV Part"; Move: Text; N: Integer; var Ret: Text)
    begin
        Ret := '-';
        case Move of
            'first':
                Ret := Format(Pg.First(), 0, 2);
            'next':
                Ret := Format(Pg.Next(), 0, 2);
            'prev':
                Ret := Format(Pg.Previous(), 0, 2);
            'last':
                Ret := Format(Pg.Last(), 0, 2);
            'gkh':
                Ret := Format(Pg.GoToKey('H2', 30), 0, 2);
            'gkn':
                Ret := Format(Pg.GoToKey('H2', N * 10), 0, 2);
            'new', 'newt':
                Pg.New();
        end;
    end;

    local procedure Act(var Pg: TestPage "LT MV Part"; Move: Text; N: Integer; Name: Text)
    var
        Ret: Text;
    begin
        if not TryMove(Pg, Move, N, Ret) then
            Ret := 'ERR ' + GetLastErrorText();
        Obs(Name, Ret + ' @' + Stand(Pg) + ' ' + Log.Take());
    end;

    local procedure Cell(N: Integer; State: Text; Change: Text; Move: Text; Expected: Text)
    var
        Line: Record "LT MV Line";
        Pg: TestPage "LT MV Part";
        I: Integer;
        Cur: Integer;
    begin
        Got := '';
        Line.DeleteAll();
        for I := 1 to N do
            Ins(I * 10);
        Commit();
        Log.Take();
        Pg.OpenEdit();
        Obs('open', Log.Take());
        Cur := 1;
        case State of
            'w20':
                Cur := 20;
            'w21':
                Cur := 21;
            'w40':
                Cur := 40;
        end;
        for I := 2 to Cur do
            Pg.Next();
        if State = 'last' then begin
            Pg.Last();
            Cur := N;
        end;
        Obs('state', '@' + Stand(Pg));
        Log.Take();
        case Change of
            'del5':
                Del(50);
            'delprev':
                Del((Cur - 1) * 10);
            'delcur':
                Del(Cur * 10);
            'app':
                Ins((N + 1) * 10);
            'ins':
                Ins(105);
        end;
        Commit();
        Act(Pg, Move, N, 'move');
        Act(Pg, 'next', N, 'then');
        Observer.Observe('cell', Got);
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    [Test]
    procedure P_60_w21_none_first()
    begin
        Cell(60, 'w21', 'none', 'first', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @1 r1x21;r1x1;c1x21|then=1 @2 r2x1;r2x2;c2x1|');
    end;

    [Test]
    procedure P_41_w21_none_next()
    begin
        Cell(41, 'w21', 'none', 'next', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @22 r22x21;r22x22;c22x21|then=1 @23 r23x22;r23x23;c23x22|');
    end;

    [Test]
    procedure P_60_w21_delprev_prev()
    begin
#if BC28PLUS and not BC29PLUS
        Cell(60, 'w21', 'delprev', 'prev', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @19 r21x21;c21x21;r19x21;r19x19;c19x20|then=1 @21 r21x19;r21x21;c21x19|');
#else
        Cell(60, 'w21', 'delprev', 'prev', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@21|move=1 @21 r21x21;c21x21;r21..22x21;r23..40x22..39;r21x40;r19x21;r18..1x19..2;r21x1;r21x21;c21x20|then=1 @22 r22x21;r22x22;c22x21|');
#endif
    end;

    [Test]
    procedure P_21_open_del5_last()
    begin
        Cell(21, 'open', 'del5', 'last', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@1|move=1 @21 r20x1;r21x20;c0x0;r21x0;r21x21;c21x1|then=1 @0 c0x0|');
    end;

    [Test]
    procedure P_60_w20_none_gkh()
    begin
        Cell(60, 'w20', 'none', 'gkh', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@20|move=1 @3 r1x20;r1x1;c1x20;r2x1;r2x2;c2x1;r3x2;r3x3;c3x2|then=1 @4 r4x3;r4x4;c4x3|');
    end;

    [Test]
    procedure P_41_open_none_new()
    begin
        Cell(41, 'open', 'none', 'new', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@1|move=- @0 r20x1;r21..40x20..39;c0x0|then=0 @0|');
    end;
}

codeunit 87004 "MV PN"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT MV Trace PN";
        Observer: Codeunit "Probe Observer";
        Got: Text;

    local procedure Obs(Name: Text; V: Text)
    begin
        Got += Name + '=' + V.TrimEnd() + '|';
    end;

    local procedure Ins(No: Integer)
    var
        Line: Record "LT MV Line";
    begin
        Line."Head No." := 'H2';
        Line."No." := No;
        Line.Val := 'OLD';
        Line.Insert();
    end;

    local procedure Del(No: Integer)
    var
        Line: Record "LT MV Line";
    begin
        Line.Get('H2', No);
        Line.Delete();
    end;

    local procedure Stand(var Pg: TestPage "LT MV Part New"): Text
    var
        T: Text;
    begin
        if not TryStand(Pg, T) then
            exit('ERR ' + GetLastErrorText());
        exit(T);
    end;

    [TryFunction]
    local procedure TryStand(var Pg: TestPage "LT MV Part New"; var T: Text)
    var
        I: Integer;
    begin
        T := Pg."No.".Value();
        if Evaluate(I, T) then
            T := Format(I / 10, 0, 9);
    end;

    [TryFunction]
    local procedure TryMove(var Pg: TestPage "LT MV Part New"; Move: Text; N: Integer; var Ret: Text)
    begin
        Ret := '-';
        case Move of
            'first':
                Ret := Format(Pg.First(), 0, 2);
            'next':
                Ret := Format(Pg.Next(), 0, 2);
            'prev':
                Ret := Format(Pg.Previous(), 0, 2);
            'last':
                Ret := Format(Pg.Last(), 0, 2);
            'gkh':
                Ret := Format(Pg.GoToKey('H2', 30), 0, 2);
            'gkn':
                Ret := Format(Pg.GoToKey('H2', N * 10), 0, 2);
            'new', 'newt':
                Pg.New();
        end;
    end;

    local procedure Act(var Pg: TestPage "LT MV Part New"; Move: Text; N: Integer; Name: Text)
    var
        Ret: Text;
    begin
        if not TryMove(Pg, Move, N, Ret) then
            Ret := 'ERR ' + GetLastErrorText();
        Obs(Name, Ret + ' @' + Stand(Pg) + ' ' + Log.Take());
    end;

    local procedure Cell(N: Integer; State: Text; Change: Text; Move: Text; Expected: Text)
    var
        Line: Record "LT MV Line";
        Pg: TestPage "LT MV Part New";
        I: Integer;
        Cur: Integer;
    begin
        Got := '';
        Line.DeleteAll();
        for I := 1 to N do
            Ins(I * 10);
        Commit();
        Log.Take();
        Pg.OpenEdit();
        Obs('open', Log.Take());
        Cur := 1;
        case State of
            'w20':
                Cur := 20;
            'w21':
                Cur := 21;
            'w40':
                Cur := 40;
        end;
        for I := 2 to Cur do
            Pg.Next();
        if State = 'last' then begin
            Pg.Last();
            Cur := N;
        end;
        Obs('state', '@' + Stand(Pg));
        Log.Take();
        case Change of
            'del5':
                Del(50);
            'delprev':
                Del((Cur - 1) * 10);
            'delcur':
                Del(Cur * 10);
            'app':
                Ins((N + 1) * 10);
            'ins':
                Ins(105);
        end;
        Commit();
        Act(Pg, Move, N, 'move');
        Act(Pg, 'next', N, 'then');
        Observer.Observe('cell', Got);
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    [Test]
    procedure P_60_w40_none_newt()
    begin
        Cell(60, 'w40', 'none', 'newt', 'open=r1..20x0..19;r1x20;r1x1;c1x0|state=@40|move=- @0 n+0x60;c0x0|then=0 @0|');
    end;
}
