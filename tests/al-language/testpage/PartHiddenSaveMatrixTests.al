// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpart/testpart-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Measured as a standalone app on a local BC 28.5 first.

codeunit 68031 "LT PHM Matrix Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Setup(Flags: Text)
    var H: Record "LT PHM Head"; L: Record "LT PHM Line"; Ot: Record "LT PHM Other"; C: Codeunit "LT PHM Ctl";
    begin
        H.DeleteAll(); L.DeleteAll(); Ot.DeleteAll();
        H."Code" := 'H1'; H.Insert(); H."Code" := 'H2'; H.Insert();
        L."Head Code" := 'H1'; L."Line No." := 10000; L.Note := 'old'; L.Insert();
        L."Line No." := 20000; L.Note := 'old2'; L.Insert();
        L."Head Code" := 'H2'; L."Line No." := 10000; L.Note := 'h2old'; L.Insert();
        if StrPos(Flags, 'a0') > 0 then begin L."Head Code" := 'A0'; L."Line No." := 10000; L.Note := 'a0old'; L.Insert(); end;
        Ot."Head Code" := 'H1'; Ot.Note := 'oth'; Ot.Insert();
        Commit();
        C.Reset(Flags);
    end;

    local procedure Done(CaseName: Text; Expected: Text)
    var C: Codeunit "LT PHM Ctl"; Observer: Codeunit "Probe Observer"; Actual: Text;
    begin
        Actual := 'E' + C.Rows() + ' ' + C.Get();
        Observer.Observe(CaseName, Actual.Trim());
        Observer.Expect(CaseName, Expected);
        Observer.Verify();
    end;
    [Test]
    procedure A_Linked_edit()
    var P: TestPage "LT PHM Doc SecLinked"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read1');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read2');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('A_Linked_edit', 'E(H1/10000=typed,) s=old;|read1;V;|type;MR;TM;HV(H1/10000=typed,);|HSet(H1/10000=typed,);s=typed;|read2;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure A_Linked_new()
    var P: TestPage "LT PHM Doc SecLinked"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read1');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read2');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('A_Linked_new', 'E(H1/15000=typed,) s=old;|read1;NR;V;|type;IR;TI;HV(H1/15000=typed,);|HSet(H1/15000=typed,);s=old;|read2;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure A_Linked_edit_noHSet()
    var P: TestPage "LT PHM Doc SecLinked"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read2');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('A_Linked_edit_noHSet', 'E(H1/10000=typed,) V;|type;MR;TM;s=typed;|read2(H1/10000=typed,);QC(OK);HC;|Close;');
    end;

    [Test]
    procedure A_FreeSame_edit()
    var P: TestPage "LT PHM Doc SecFree"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read1');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read2');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('A_FreeSame_edit', 'E(H1/10000=typed,) s=old;|read1;V;|type;MR;TM;HV(H1/10000=typed,);|HSet(H1/10000=typed,);s=typed;|read2;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure A_FreeSame_new()
    var P: TestPage "LT PHM Doc SecFree"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read1');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read2');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('A_FreeSame_new', 'E(H1/15000=typed,) s=old;|read1;NR;V;|type;IR;TI;HV(H1/15000=typed,);|HSet(H1/15000=typed,);s=old;|read2;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure A_FreeSame_edit_noHSet()
    var P: TestPage "LT PHM Doc SecFree"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read2');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('A_FreeSame_edit_noHSet', 'E(H1/10000=typed,) V;|type;MR;TM;s=typed;|read2(H1/10000=typed,);QC(OK);HC;|Close;');
    end;

    [Test]
    procedure A_FreeOther_edit()
    var P: TestPage "LT PHM Doc SecFree"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('a0');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read1');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read2');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('A_FreeOther_edit', 'E(H1/10000=typed,) s=a0old;|read1;V;|type;MR;TM;HV(H1/10000=typed,);|HSet(H1/10000=typed,);s=a0old;|read2;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure A_FreeOther_new()
    var P: TestPage "LT PHM Doc SecFree"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('a0');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read1');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read2');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('A_FreeOther_new', 'E(H1/15000=typed,) s=a0old;|read1;NR;V;|type;IR;TI;HV(H1/15000=typed,);|HSet(H1/15000=typed,);s=a0old;|read2;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure A_FreeOther_edit_noHSet()
    var P: TestPage "LT PHM Doc SecFree"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('a0');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read2');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('A_FreeOther_edit_noHSet', 'E(H1/10000=typed,) V;|type;MR;TM;s=a0old;|read2(H1/10000=typed,);QC(OK);HC;|Close;');
    end;

    [Test]
    procedure A_CardPart_edit()
    var P: TestPage "LT PHM Doc SecCard"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read1');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read2');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('A_CardPart_edit', 'E(H1/10000=typed,) s=old;|read1;V;|type;MR;TM;HV(H1/10000=typed,);|HSet(H1/10000=typed,);s=typed;|read2;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure A_CardPart_new()
    var P: TestPage "LT PHM Doc SecCard"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read1');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read2');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('A_CardPart_new', 'E(H1/15000=typed,) s=old;|read1;NR;V;|type;IR;TI;HV(H1/15000=typed,);|HSet(H1/15000=typed,);s=old;|read2;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure A_CardPart_edit_noHSet()
    var P: TestPage "LT PHM Doc SecCard"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read2');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('A_CardPart_edit_noHSet', 'E(H1/10000=typed,) V;|type;MR;TM;s=typed;|read2(H1/10000=typed,);QC(OK);HC;|Close;');
    end;

    [Test]
    procedure A_Hidden_edit()
    var P: TestPage "LT PHM Doc SecHidden"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read1');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read2');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('A_Hidden_edit', 'E(H1/10000=typed,) s=old;|read1;V;|type;MR;TM;HV(H1/10000=typed,);|HSet(H1/10000=typed,);s=typed;|read2;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure A_Hidden_new()
    var P: TestPage "LT PHM Doc SecHidden"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read1');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read2');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('A_Hidden_new', 'E(H1/15000=typed,) s=old;|read1;NR;V;|type;IR;TI;HV(H1/15000=typed,);|HSet(H1/15000=typed,);s=old;|read2;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure A_Hidden_edit_noHSet()
    var P: TestPage "LT PHM Doc SecHidden"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read2');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('A_Hidden_edit_noHSet', 'E(H1/10000=typed,) V;|type;MR;TM;s=typed;|read2(H1/10000=typed,);QC(OK);HC;|Close;');
    end;

    [Test]
    procedure A_OtherTable_edit()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read1');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read2');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('A_OtherTable_edit', 'E(H1/10000=typed,) s=oth;|read1;V;|type;MR;TM;HV(H1/10000=typed,);|HSet(H1/10000=typed,);s=oth;|read2;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure A_OtherTable_new()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read1');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read2');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('A_OtherTable_new', 'E(H1/15000=typed,) s=oth;|read1;NR;V;|type;IR;TI;HV(H1/15000=typed,);|HSet(H1/15000=typed,);s=oth;|read2;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure A_OtherTable_edit_noHSet()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin C.Log('s=' + Format(P.Second.NoteCtl.Value())); Commit(); Error('ran'); end; C.After('read2');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('A_OtherTable_edit_noHSet', 'E(H1/10000=typed,) V;|type;MR;TM;s=oth;|read2(H1/10000=typed,);QC(OK);HC;|Close;');
    end;


    // RefusedSave
    [Test]
    procedure B_NoMod_Close()
    var P: TestPage "LT PHM Card NoMod"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_NoMod_Close', 'E() V;|type;|Close!Page cannot be saved.{TestWrapped};');
    end;

    [Test]
    procedure B_NoMod_OK()
    var P: TestPage "LT PHM Card NoMod"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.OK().Invoke(); Commit(); Error('ran'); end; C.After('OK');
        Done('B_NoMod_OK', 'E() V;|type;|OK;');
    end;

    [Test]
    procedure B_NoMod_Act()
    var P: TestPage "LT PHM Card NoMod"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Look.Invoke(); Commit(); Error('ran'); end; C.After('Act');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_NoMod_Act', 'E() V;|type;|Act;|Close;');
    end;

    [Test]
    procedure B_NoMod_HSet()
    var P: TestPage "LT PHM Card NoMod"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_NoMod_HSet', 'E() V;|type;HV();|HSet!Validation error for Field: ,  Message = ''Page cannot be saved.''{TestValidation};|Close;');
    end;

    [Test]
    procedure B_NoMod_Sib()
    var P: TestPage "LT PHM Card NoMod"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Second.NoteCtl.SetValue('sib'); Commit(); Error('ran'); end; C.After('Sib');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_NoMod_Sib', 'E() V;|type;2.V;|Sib;|Close;');
    end;

    [Test]
    procedure B_NoIns_Close()
    var P: TestPage "LT PHM Card NoIns"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_NoIns_Close', 'E() |type!New method failed because Insert is not allowed. Page = LT PHM Lines NoIns, Id = 68032.{DB:ClientInsertDenied};QC(OK);HC;|Close;');
    end;

    [Test]
    procedure B_NoIns_OK()
    var P: TestPage "LT PHM Card NoIns"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.OK().Invoke(); Commit(); Error('ran'); end; C.After('OK');
        Done('B_NoIns_OK', 'E() |type!New method failed because Insert is not allowed. Page = LT PHM Lines NoIns, Id = 68032.{DB:ClientInsertDenied};QC(OK);HC;|OK;');
    end;

    [Test]
    procedure B_NoIns_Act()
    var P: TestPage "LT PHM Card NoIns"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Look.Invoke(); Commit(); Error('ran'); end; C.After('Act');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_NoIns_Act', 'E() |type!New method failed because Insert is not allowed. Page = LT PHM Lines NoIns, Id = 68032.{DB:ClientInsertDenied};HA();|Act;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure B_NoIns_HSet()
    var P: TestPage "LT PHM Card NoIns"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_NoIns_HSet', 'E() |type!New method failed because Insert is not allowed. Page = LT PHM Lines NoIns, Id = 68032.{DB:ClientInsertDenied};HV();|HSet;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure B_NoIns_Sib()
    var P: TestPage "LT PHM Card NoIns"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Second.NoteCtl.SetValue('sib'); Commit(); Error('ran'); end; C.After('Sib');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_NoIns_Sib', 'E() |type!New method failed because Insert is not allowed. Page = LT PHM Lines NoIns, Id = 68032.{DB:ClientInsertDenied};2.V;|Sib;2.MR;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure B_TErrMod_Close()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('terrmod');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_TErrMod_Close', 'E() V;|type;MR;TM;|Close!TABLE MODIFY ERR{TestWrapped};');
    end;

    [Test]
    procedure B_TErrMod_OK()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('terrmod');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.OK().Invoke(); Commit(); Error('ran'); end; C.After('OK');
        Done('B_TErrMod_OK', 'E() V;|type;MR;TM;|OK;');
    end;

    [Test]
    procedure B_TErrMod_Act()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('terrmod');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Look.Invoke(); Commit(); Error('ran'); end; C.After('Act');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_TErrMod_Act', 'E() V;|type;MR;TM;|Act;|Close;');
    end;

    [Test]
    procedure B_TErrMod_HSet()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('terrmod');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_TErrMod_HSet', 'E() V;|type;MR;TM;HV();|HSet!Validation error for Field: ,  Message = ''TABLE MODIFY ERR''{TestValidation};|Close;');
    end;

    [Test]
    procedure B_TErrMod_Sib()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('terrmod');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Second.NoteCtl.SetValue('sib'); Commit(); Error('ran'); end; C.After('Sib');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_TErrMod_Sib', 'E() V;|type;MR;TM;2.V;|Sib;|Close;');
    end;

    [Test]
    procedure B_TErrIns_Close()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('terrins');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_TErrIns_Close', 'E() NR;V;|type;IR;TI;|Close!TABLE INSERT ERR{TestWrapped};');
    end;

    [Test]
    procedure B_TErrIns_OK()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('terrins');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.OK().Invoke(); Commit(); Error('ran'); end; C.After('OK');
        Done('B_TErrIns_OK', 'E() NR;V;|type;IR;TI;|OK;');
    end;

    [Test]
    procedure B_TErrIns_Act()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('terrins');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Look.Invoke(); Commit(); Error('ran'); end; C.After('Act');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_TErrIns_Act', 'E() NR;V;|type;IR;TI;|Act;|Close;');
    end;

    [Test]
    procedure B_TErrIns_HSet()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('terrins');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_TErrIns_HSet', 'E() NR;V;|type;IR;TI;HV();|HSet!Validation error for Field: ,  Message = ''TABLE INSERT ERR''{TestValidation};|Close;');
    end;

    [Test]
    procedure B_TErrIns_Sib()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('terrins');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Second.NoteCtl.SetValue('sib'); Commit(); Error('ran'); end; C.After('Sib');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_TErrIns_Sib', 'E() NR;V;|type;IR;TI;2.V;|Sib;|Close;');
    end;

    [Test]
    procedure B_ModFalse_Close()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('modfalse');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_ModFalse_Close', 'E() V;|type;MR;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure B_ModFalse_OK()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('modfalse');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.OK().Invoke(); Commit(); Error('ran'); end; C.After('OK');
        Done('B_ModFalse_OK', 'E() V;|type;MR;QC(OK);HC;|OK;');
    end;

    [Test]
    procedure B_ModFalse_Act()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('modfalse');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Look.Invoke(); Commit(); Error('ran'); end; C.After('Act');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_ModFalse_Act', 'E() V;|type;MR;HA();|Act;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure B_ModFalse_HSet()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('modfalse');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_ModFalse_HSet', 'E() V;|type;MR;HV();|HSet;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure B_ModFalse_Sib()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('modfalse');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Second.NoteCtl.SetValue('sib'); Commit(); Error('ran'); end; C.After('Sib');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_ModFalse_Sib', 'E() V;|type;MR;2.V;|Sib;2.MR;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure B_InsFalse_Close()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('insfalse');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_InsFalse_Close', 'E() NR;V;|type;IR;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure B_InsFalse_OK()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('insfalse');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.OK().Invoke(); Commit(); Error('ran'); end; C.After('OK');
        Done('B_InsFalse_OK', 'E() NR;V;|type;IR;QC(OK);HC;|OK;');
    end;

    [Test]
    procedure B_InsFalse_Act()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('insfalse');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Look.Invoke(); Commit(); Error('ran'); end; C.After('Act');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_InsFalse_Act', 'E() NR;V;|type;IR;HA();|Act;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure B_InsFalse_HSet()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('insfalse');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_InsFalse_HSet', 'E() NR;V;|type;IR;HV();|HSet!Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''{TestValidation};QC(OK);HC;|Close;');
    end;

    [Test]
    procedure B_InsFalse_Sib()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('insfalse');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Second.NoteCtl.SetValue('sib'); Commit(); Error('ran'); end; C.After('Sib');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_InsFalse_Sib', 'E() NR;V;|type;IR;2.V;|Sib;2.MR;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure B_TestField_Close()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('testfield');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_TestField_Close', 'E() V;|type!Validation error for Field: NoteCtl,  Message = ''Extra must have a value in LT PHM Line: Head Code=H1, Line No.=10000. It cannot be zero or empty.''{TestValidation};|Close;');
    end;

    [Test]
    procedure B_TestField_OK()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('testfield');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.OK().Invoke(); Commit(); Error('ran'); end; C.After('OK');
        Done('B_TestField_OK', 'E() V;|type!Validation error for Field: NoteCtl,  Message = ''Extra must have a value in LT PHM Line: Head Code=H1, Line No.=10000. It cannot be zero or empty.''{TestValidation};|OK;');
    end;

    [Test]
    procedure B_TestField_Act()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('testfield');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Look.Invoke(); Commit(); Error('ran'); end; C.After('Act');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_TestField_Act', 'E() V;|type!Validation error for Field: NoteCtl,  Message = ''Extra must have a value in LT PHM Line: Head Code=H1, Line No.=10000. It cannot be zero or empty.''{TestValidation};|Act;|Close;');
    end;

    [Test]
    procedure B_TestField_HSet()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('testfield');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_TestField_HSet', 'E() V;|type!Validation error for Field: NoteCtl,  Message = ''Extra must have a value in LT PHM Line: Head Code=H1, Line No.=10000. It cannot be zero or empty.''{TestValidation};HV();|HSet;|Close;');
    end;

    [Test]
    procedure B_TestField_Sib()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('testfield');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Second.NoteCtl.SetValue('sib'); Commit(); Error('ran'); end; C.After('Sib');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('B_TestField_Sib', 'E() V;|type!Validation error for Field: NoteCtl,  Message = ''Extra must have a value in LT PHM Line: Head Code=H1, Line No.=10000. It cannot be zero or empty.''{TestValidation};2.V;|Sib;|Close;');
    end;


    // Routes
    [Test]
    procedure C_Card_Edit_Close()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('C_Card_Edit_Close', 'E(H1/10000=typed,) V;|type;MR;TM;QC(OK);HC;|Close(H1/10000=typed,);');
    end;

    [Test]
    procedure C_Card_Edit_OK()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.OK().Invoke(); Commit(); Error('ran'); end; C.After('OK');
        Done('C_Card_Edit_OK', 'E(H1/10000=typed,) V;|type;MR;TM;QC(OK);HC;|OK(H1/10000=typed,);');
    end;

    [Test]
    procedure C_Card_Edit_Cancel()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Cancel().Invoke(); Commit(); Error('ran'); end; C.After('Cancel');
        Done('C_Card_Edit_Cancel', 'E() V;|type;|Cancel!The built-in action = Cancel is not found on the page.{TestActionNotFound};');
    end;

    [Test]
    procedure C_Card_Edit_Yes()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Yes().Invoke(); Commit(); Error('ran'); end; C.After('Yes');
        Done('C_Card_Edit_Yes', 'E() V;|type;|Yes!The built-in action = Yes is not found on the page.{TestActionNotFound};');
    end;

    [Test]
    procedure C_Card_Edit_No()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.No().Invoke(); Commit(); Error('ran'); end; C.After('No');
        Done('C_Card_Edit_No', 'E() V;|type;|No!The built-in action = No is not found on the page.{TestActionNotFound};');
    end;

    [Test]
    procedure C_Doc_Edit_Close()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('C_Doc_Edit_Close', 'E(H1/10000=typed,) V;|type;MR;TM;QC(OK);HC;|Close(H1/10000=typed,);');
    end;

    [Test]
    procedure C_Doc_Edit_OK()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.OK().Invoke(); Commit(); Error('ran'); end; C.After('OK');
        Done('C_Doc_Edit_OK', 'E(H1/10000=typed,) V;|type;MR;TM;QC(OK);HC;|OK(H1/10000=typed,);');
    end;

    [Test]
    procedure C_Doc_Edit_Cancel()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Cancel().Invoke(); Commit(); Error('ran'); end; C.After('Cancel');
        Done('C_Doc_Edit_Cancel', 'E() V;|type;|Cancel!The built-in action = Cancel is not found on the page.{TestActionNotFound};');
    end;

    [Test]
    procedure C_Doc_Edit_Yes()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Yes().Invoke(); Commit(); Error('ran'); end; C.After('Yes');
        Done('C_Doc_Edit_Yes', 'E() V;|type;|Yes!The built-in action = Yes is not found on the page.{TestActionNotFound};');
    end;

    [Test]
    procedure C_Doc_Edit_No()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.No().Invoke(); Commit(); Error('ran'); end; C.After('No');
        Done('C_Doc_Edit_No', 'E() V;|type;|No!The built-in action = No is not found on the page.{TestActionNotFound};');
    end;

    [Test]
    procedure C_Card_View_Close()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenView(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('C_Card_View_Close', 'E(H1/10000=typed,) V;|type;MR;TM;QC(OK);HC;|Close(H1/10000=typed,);');
    end;

    [Test]
    procedure C_Card_New_Close()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenNew(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.CodeCtl.SetValue('N1'); Commit(); Error('ran'); end; C.After('key');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('C_Card_New_Close', 'E(N1/10000=typed,head N1,) NR;|key;NR;V;|type(head N1,);IR;TI;QC(OK);HC;|Close(N1/10000=typed,head N1,);');
    end;

    [Test]
    procedure C_Doc_New_Close()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenNew(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.CodeCtl.SetValue('N1'); Commit(); Error('ran'); end; C.After('key');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('C_Doc_New_Close', 'E(N1/10000=typed,head N1,) NR;|key;NR;V;|type(head N1,);IR;TI;QC(OK);HC;|Close(N1/10000=typed,head N1,);');
    end;

    [Test]
    procedure C_Card_Trap_Close()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.Trap(); H.Get('H1'); Page.Run(Page::"LT PHM Card", H); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('C_Card_Trap_Close', 'E(H1/10000=typed,) V;|type;MR;TM;QC(OK);HC;|Close(H1/10000=typed,);');
    end;

    [Test]
    procedure C_Worksheet_Close()
    var P: TestPage "LT PHM Worksheet"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('C_Worksheet_Close', 'E(H1/10000=typed,) V;|type;MR;TM;QC(OK);HC;|Close(H1/10000=typed,);');
    end;

    [Test]
    procedure C_Worksheet_OK()
    var P: TestPage "LT PHM Worksheet"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.OK().Invoke(); Commit(); Error('ran'); end; C.After('OK');
        Done('C_Worksheet_OK', 'E(H1/10000=typed,) V;|type;MR;TM;QC(OK);HC;|OK(H1/10000=typed,);');
    end;

    [Test]
    procedure C_Worksheet_Cancel()
    var P: TestPage "LT PHM Worksheet"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Cancel().Invoke(); Commit(); Error('ran'); end; C.After('Cancel');
        Done('C_Worksheet_Cancel', 'E() V;|type;|Cancel!The built-in action = Cancel is not found on the page.{TestActionNotFound};');
    end;

    [Test]
    procedure C_Worksheet_Act()
    var P: TestPage "LT PHM Worksheet"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Look.Invoke(); Commit(); Error('ran'); end; C.After('Act');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('C_Worksheet_Act', 'E(H1/10000=typed,) V;|type;MR;TM;HA(H1/10000=typed,);|Act(H1/10000=typed,);QC(OK);HC;|Close;');
    end;

    [Test]
    procedure C_Worksheet_HSet()
    var P: TestPage "LT PHM Worksheet"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('C_Worksheet_HSet', 'E(H1/10000=typed,) V;|type;MR;TM;HV(H1/10000=typed,);|HSet(H1/10000=typed,);QC(OK);HC;|Close;');
    end;

    [Test]
    procedure C_List_Close()
    var P: TestPage "LT PHM List"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('C_List_Close', 'E(H1/10000=typed,) V;|type;MR;TM;QC(OK);HC;|Close(H1/10000=typed,);');
    end;

    [Test]
    procedure C_List_OK()
    var P: TestPage "LT PHM List"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.OK().Invoke(); Commit(); Error('ran'); end; C.After('OK');
        Done('C_List_OK', 'E(H1/10000=typed,) V;|type;MR;TM;QC(OK);HC;|OK(H1/10000=typed,);');
    end;

    [Test]
    procedure C_List_Cancel()
    var P: TestPage "LT PHM List"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Cancel().Invoke(); Commit(); Error('ran'); end; C.After('Cancel');
        Done('C_List_Cancel', 'E() V;|type;|Cancel!The built-in action = Cancel is not found on the page.{TestActionNotFound};');
    end;

    [Test]
    procedure C_List_Act()
    var P: TestPage "LT PHM List"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Look.Invoke(); Commit(); Error('ran'); end; C.After('Act');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('C_List_Act', 'E(H1/10000=typed,) V;|type;MR;TM;HA(H1/10000=typed,);|Act(H1/10000=typed,);QC(OK);HC;|Close;');
    end;

    [Test]
    procedure C_List_HSet()
    var P: TestPage "LT PHM List"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('C_List_HSet', 'E(H1/10000=typed,) V;|type;MR;TM;HV(H1/10000=typed,);|HSet(H1/10000=typed,);QC(OK);HC;|Close;');
    end;

    [Test]
    procedure C_Dialog_Close()
    var P: TestPage "LT PHM Dialog"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('C_Dialog_Close', 'E(H1/10000=typed,) V;|type;MR;TM;QC(Cancel);HC;|Close(H1/10000=typed,);');
    end;

    [Test]
    procedure C_Dialog_OK()
    var P: TestPage "LT PHM Dialog"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.OK().Invoke(); Commit(); Error('ran'); end; C.After('OK');
        Done('C_Dialog_OK', 'E(H1/10000=typed,) V;|type;MR;TM;QC(OK);HC;|OK(H1/10000=typed,);');
    end;

    [Test]
    procedure C_Dialog_Cancel()
    var P: TestPage "LT PHM Dialog"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Cancel().Invoke(); Commit(); Error('ran'); end; C.After('Cancel');
        Done('C_Dialog_Cancel', 'E(H1/10000=typed,) V;|type;MR;TM;QC(Cancel);HC;|Cancel(H1/10000=typed,);');
    end;

    [Test]
    procedure C_Dialog_Act()
    var P: TestPage "LT PHM Dialog"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Look.Invoke(); Commit(); Error('ran'); end; C.After('Act');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('C_Dialog_Act', 'E(H1/10000=typed,) V;|type;|Act!{TestActionNotFound};MR;TM;QC(Cancel);HC;|Close(H1/10000=typed,);');
    end;

    [Test]
    procedure C_Dialog_HSet()
    var P: TestPage "LT PHM Dialog"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('C_Dialog_HSet', 'E(H1/10000=typed,) V;|type;MR;TM;HV(H1/10000=typed,);|HSet(H1/10000=typed,);QC(Cancel);HC;|Close;');
    end;

    [Test]
    procedure C_Navigate_Close()
    var P: TestPage "LT PHM Navigate"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('C_Navigate_Close', 'E(H1/10000=typed,) V;|type;MR;TM;QC(OK);HC;|Close(H1/10000=typed,);');
    end;

    [Test]
    procedure C_Navigate_OK()
    var P: TestPage "LT PHM Navigate"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.OK().Invoke(); Commit(); Error('ran'); end; C.After('OK');
        Done('C_Navigate_OK', 'E(H1/10000=typed,) V;|type;MR;TM;QC(OK);HC;|OK(H1/10000=typed,);');
    end;

    [Test]
    procedure C_Navigate_Cancel()
    var P: TestPage "LT PHM Navigate"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Cancel().Invoke(); Commit(); Error('ran'); end; C.After('Cancel');
        Done('C_Navigate_Cancel', 'E() V;|type;|Cancel!The built-in action = Cancel is not found on the page.{TestActionNotFound};');
    end;

    [Test]
    procedure C_Navigate_Act()
    var P: TestPage "LT PHM Navigate"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Look.Invoke(); Commit(); Error('ran'); end; C.After('Act');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('C_Navigate_Act', 'E(H1/10000=typed,) V;|type;MR;TM;HA(H1/10000=typed,);|Act(H1/10000=typed,);QC(OK);HC;|Close;');
    end;

    [Test]
    procedure C_Navigate_HSet()
    var P: TestPage "LT PHM Navigate"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('C_Navigate_HSet', 'E(H1/10000=typed,) V;|type;MR;TM;HV(H1/10000=typed,);|HSet(H1/10000=typed,);QC(OK);HC;|Close;');
    end;

    [Test]
    procedure C_NoLink_Close()
    var P: TestPage "LT PHM Card NoLink"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('C_NoLink_Close', 'E(H1/10000=typed,) V;|type;MR;TM;QC(OK);HC;|Close(H1/10000=typed,);');
    end;

    [Test]
    procedure C_NoLink_OK()
    var P: TestPage "LT PHM Card NoLink"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.OK().Invoke(); Commit(); Error('ran'); end; C.After('OK');
        Done('C_NoLink_OK', 'E(H1/10000=typed,) V;|type;MR;TM;QC(OK);HC;|OK(H1/10000=typed,);');
    end;

    [Test]
    procedure C_NoLink_Cancel()
    var P: TestPage "LT PHM Card NoLink"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Cancel().Invoke(); Commit(); Error('ran'); end; C.After('Cancel');
        Done('C_NoLink_Cancel', 'E() V;|type;|Cancel!The built-in action = Cancel is not found on the page.{TestActionNotFound};');
    end;

    [Test]
    procedure C_NoLink_Act()
    var P: TestPage "LT PHM Card NoLink"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Look.Invoke(); Commit(); Error('ran'); end; C.After('Act');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('C_NoLink_Act', 'E(H1/10000=typed,) V;|type;MR;TM;HA(H1/10000=typed,);|Act(H1/10000=typed,);QC(OK);HC;|Close;');
    end;

    [Test]
    procedure C_NoLink_HSet()
    var P: TestPage "LT PHM Card NoLink"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('C_NoLink_HSet', 'E(H1/10000=typed,) V;|type;MR;TM;HV(H1/10000=typed,);|HSet(H1/10000=typed,);QC(OK);HC;|Close;');
    end;

    [Test]
    [HandlerFunctions('HMOK')]
    procedure C_Modal_OK()
    var C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head"; Pg: Page "LT PHM Card"; A: Action;
    begin
        Setup('');
        asserterror begin H.Get('H1'); A := Page.RunModal(Page::"LT PHM Card", H); C.Log('ret=' + Format(A)); Commit(); Error('ran'); end; C.After('run');
        Done('C_Modal_OK', 'E(H1/10000=typed,) V;MR;TM;QC(LookupOK);HC;ret=LookupOK;|run(H1/10000=typed,);');
    end;

    [Test]
    [HandlerFunctions('HMOK')]
    procedure C_Lookup_OK()
    var C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head"; Pg: Page "LT PHM Card"; A: Action;
    begin
        Setup('');
        asserterror begin H.Get('H1'); Pg.LookupMode(true); Pg.SetRecord(H); A := Pg.RunModal(); C.Log('ret=' + Format(A)); Commit(); Error('ran'); end; C.After('run');
        Done('C_Lookup_OK', 'E(H1/10000=typed,) V;MR;TM;QC(LookupOK);HC;ret=LookupOK;|run(H1/10000=typed,);');
    end;

    [Test]
    [HandlerFunctions('HPOK')]
    procedure C_Run_OK()
    var C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head"; Pg: Page "LT PHM Card"; A: Action;
    begin
        Setup('');
        asserterror begin H.Get('H1'); Page.Run(Page::"LT PHM Card", H); Commit(); Error('ran'); end; C.After('run');
        Done('C_Run_OK', 'E(H1/10000=typed,) V;MR;TM;QC(OK);HC;|run(H1/10000=typed,);');
    end;

    [Test]
    [HandlerFunctions('HMCancel')]
    procedure C_Modal_Cancel()
    var C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head"; Pg: Page "LT PHM Card"; A: Action;
    begin
        Setup('');
        asserterror begin H.Get('H1'); A := Page.RunModal(Page::"LT PHM Card", H); C.Log('ret=' + Format(A)); Commit(); Error('ran'); end; C.After('run');
        Done('C_Modal_Cancel', 'E(H1/10000=typed,) V;MR;TM;QC(LookupCancel);HC;ret=LookupCancel;|run(H1/10000=typed,);');
    end;

    [Test]
    [HandlerFunctions('HMCancel')]
    procedure C_Lookup_Cancel()
    var C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head"; Pg: Page "LT PHM Card"; A: Action;
    begin
        Setup('');
        asserterror begin H.Get('H1'); Pg.LookupMode(true); Pg.SetRecord(H); A := Pg.RunModal(); C.Log('ret=' + Format(A)); Commit(); Error('ran'); end; C.After('run');
        Done('C_Lookup_Cancel', 'E(H1/10000=typed,) V;MR;TM;QC(LookupCancel);HC;ret=LookupCancel;|run(H1/10000=typed,);');
    end;

    [Test]
    [HandlerFunctions('HPCancel')]
    procedure C_Run_Cancel()
    var C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head"; Pg: Page "LT PHM Card"; A: Action;
    begin
        Setup('');
        asserterror begin H.Get('H1'); Page.Run(Page::"LT PHM Card", H); Commit(); Error('ran'); end; C.After('run');
        Done('C_Run_Cancel', 'E() V;MR;TM;QC(OK);HC;|run!The built-in action = Cancel is not found on the page.{TestActionNotFound}();');
    end;

    [Test]
    [HandlerFunctions('HMReturn')]
    procedure C_Modal_Return()
    var C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head"; Pg: Page "LT PHM Card"; A: Action;
    begin
        Setup('');
        asserterror begin H.Get('H1'); A := Page.RunModal(Page::"LT PHM Card", H); C.Log('ret=' + Format(A)); Commit(); Error('ran'); end; C.After('run');
        Done('C_Modal_Return', 'E(H1/10000=typed,) V;MR;TM;QC(LookupCancel);HC;ret=LookupCancel;|run(H1/10000=typed,);');
    end;

    [Test]
    [HandlerFunctions('HMReturn')]
    procedure C_Lookup_Return()
    var C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head"; Pg: Page "LT PHM Card"; A: Action;
    begin
        Setup('');
        asserterror begin H.Get('H1'); Pg.LookupMode(true); Pg.SetRecord(H); A := Pg.RunModal(); C.Log('ret=' + Format(A)); Commit(); Error('ran'); end; C.After('run');
        Done('C_Lookup_Return', 'E(H1/10000=typed,) V;MR;TM;QC(LookupCancel);HC;ret=LookupCancel;|run(H1/10000=typed,);');
    end;

    [Test]
    [HandlerFunctions('HPReturn')]
    procedure C_Run_Return()
    var C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head"; Pg: Page "LT PHM Card"; A: Action;
    begin
        Setup('');
        asserterror begin H.Get('H1'); Page.Run(Page::"LT PHM Card", H); Commit(); Error('ran'); end; C.After('run');
        Done('C_Run_Return', 'E(H1/10000=typed,) V;MR;TM;QC(OK);HC;|run(H1/10000=typed,);');
    end;

    [ModalPageHandler]
    procedure HMOK(var P: TestPage "LT PHM Card")
    begin
        P.Lines.NoteCtl.SetValue('typed');
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure HPOK(var P: TestPage "LT PHM Card")
    begin
        P.Lines.NoteCtl.SetValue('typed');
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HMCancel(var P: TestPage "LT PHM Card")
    begin
        P.Lines.NoteCtl.SetValue('typed');
        P.Cancel().Invoke();
    end;

    [PageHandler]
    procedure HPCancel(var P: TestPage "LT PHM Card")
    begin
        P.Lines.NoteCtl.SetValue('typed');
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HMReturn(var P: TestPage "LT PHM Card")
    begin
        P.Lines.NoteCtl.SetValue('typed');
        
    end;

    [PageHandler]
    procedure HPReturn(var P: TestPage "LT PHM Card")
    begin
        P.Lines.NoteCtl.SetValue('typed');
        
    end;


    // SecondWrite
    [Test]
    procedure D_Two_edit_Close()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type1');
        asserterror begin P.Lines.NoteCtl.SetValue('typed2'); Commit(); Error('ran'); end; C.After('type2');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('D_Two_edit_Close', 'E(H1/10000=typed2,) V;|type1;V;|type2;MR;TM;QC(OK);HC;|Close(H1/10000=typed2,);');
    end;

    [Test]
    procedure D_Two_edit_Next()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); P.Lines.NoteCtl.SetValue('typed2'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin C.Log(Format(P.Lines.Next())); Commit(); Error('ran'); end; C.After('Next');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('D_Two_edit_Next', 'E(H1/10000=typed2,) V;V;|type;MR;TM;Yes;|Next(H1/10000=typed2,);QC(OK);HC;|Close;');
    end;

    [Test]
    procedure D_Two_new_Close()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type1');
        asserterror begin P.Lines.NoteCtl.SetValue('typed2'); Commit(); Error('ran'); end; C.After('type2');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('D_Two_new_Close', 'E(H1/15000=typed2,) NR;V;|type1;V;|type2;IR;TI;QC(OK);HC;|Close(H1/15000=typed2,);');
    end;

    [Test]
    procedure D_Two_new_Next()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); P.Lines.NoteCtl.SetValue('typed2'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin C.Log(Format(P.Lines.Next())); Commit(); Error('ran'); end; C.After('Next');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('D_Two_new_Next', 'E(H1/15000=typed2,) NR;V;V;|type;IR;TI;Yes;|Next(H1/15000=typed2,);QC(OK);HC;|Close;');
    end;

    [Test]
    procedure D_Same_Close()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('old'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('D_Same_Close', 'E() V;|type;MR;TM;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure D_Same_Act()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('old'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Look.Invoke(); Commit(); Error('ran'); end; C.After('Act');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('D_Same_Act', 'E() V;|type;MR;TM;HA();|Act;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure D_Same_HSet()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('old'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Poke.SetValue('x'); Commit(); Error('ran'); end; C.After('HSet');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('D_Same_HSet', 'E() V;|type;MR;TM;HV();|HSet;QC(OK);HC;|Close;');
    end;

    [Test]
    procedure D_Back_Close()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); P.Lines.NoteCtl.SetValue('old'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('D_Back_Close', 'E() V;V;|type;MR;TM;QC(OK);HC;|Close;');
    end;


    // HostMove
    [Test]
    procedure E_Linked_GoToRecord()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin H.Get('H2'); P.GoToRecord(H); Commit(); Error('ran'); end; C.After('GoToRecord');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('E_Linked_GoToRecord', 'E(H1/10000=typed,) V;|type;MR;TM;|GoToRecord(H1/10000=typed,);QC(OK);HC;|Close;');
    end;

    [Test]
    procedure E_Linked_GoToKey()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin C.Log(Format(P.GoToKey('H2'))); Commit(); Error('ran'); end; C.After('GoToKey');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('E_Linked_GoToKey', 'E(H1/10000=typed,) V;|type;MR;TM;Yes;|GoToKey(H1/10000=typed,);QC(OK);HC;|Close;');
    end;

    [Test]
    procedure E_Linked_Next()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin C.Log(Format(P.Next())); Commit(); Error('ran'); end; C.After('Next');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('E_Linked_Next', 'E(H1/10000=typed,) V;|type;MR;TM;Yes;|Next(H1/10000=typed,);QC(OK);HC;|Close;');
    end;

    [Test]
    procedure E_Linked_Previous()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin C.Log(Format(P.GoToKey('H2'))); Commit(); Error('ran'); end; C.After('pre');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin C.Log(Format(P.Previous())); Commit(); Error('ran'); end; C.After('Previous');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('E_Linked_Previous', 'E(H2/10000=typed,) Yes;|pre;V;|type;MR;TM;Yes;|Previous(H2/10000=typed,);QC(OK);HC;|Close;');
    end;

    [Test]
    procedure E_Linked_First()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin C.Log(Format(P.GoToKey('H2'))); Commit(); Error('ran'); end; C.After('pre');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin C.Log(Format(P.First())); Commit(); Error('ran'); end; C.After('First');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('E_Linked_First', 'E(H2/10000=typed,) Yes;|pre;V;|type;MR;TM;Yes;|First(H2/10000=typed,);QC(OK);HC;|Close;');
    end;

    [Test]
    procedure E_Linked_Filter()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Filter.SetFilter("Code", 'H2'); Commit(); Error('ran'); end; C.After('Filter');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('E_Linked_Filter', 'E(H1/10000=typed,) V;|type;MR;TM;|Filter(H1/10000=typed,);QC(OK);HC;|Close;');
    end;

    [Test]
    procedure E_Linked_New()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.New(); Commit(); Error('ran'); end; C.After('New');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('E_Linked_New', 'E(H1/10000=typed,) V;|type;|New;MR;TM;QC(OK);HC;|Close(H1/10000=typed,);');
    end;

    [Test]
    procedure E_Linked_SameRecord()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin H.Get('H1'); P.GoToRecord(H); Commit(); Error('ran'); end; C.After('SameRecord');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('E_Linked_SameRecord', 'E(H1/10000=typed,) V;|type;|SameRecord;MR;TM;QC(OK);HC;|Close(H1/10000=typed,);');
    end;

    [Test]
    procedure E_Linked_newRow_GoToRecord()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin H.Get('H2'); P.GoToRecord(H); Commit(); Error('ran'); end; C.After('GoToRecord');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('E_Linked_newRow_GoToRecord', 'E(H1/15000=typed,) NR;V;|type;IR;TI;|GoToRecord(H1/15000=typed,);QC(OK);HC;|Close;');
    end;

    [Test]
    procedure E_NoLink_GoToRecord()
    var P: TestPage "LT PHM Card NoLink"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin H.Get('H2'); P.GoToRecord(H); Commit(); Error('ran'); end; C.After('GoToRecord');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('E_NoLink_GoToRecord', 'E(H1/10000=typed,) V;|type;|GoToRecord;MR;TM;QC(OK);HC;|Close(H1/10000=typed,);');
    end;

    [Test]
    procedure E_NoLink_GoToKey()
    var P: TestPage "LT PHM Card NoLink"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin C.Log(Format(P.GoToKey('H2'))); Commit(); Error('ran'); end; C.After('GoToKey');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('E_NoLink_GoToKey', 'E(H1/10000=typed,) V;|type;Yes;|GoToKey;MR;TM;QC(OK);HC;|Close(H1/10000=typed,);');
    end;

    [Test]
    procedure E_NoLink_Next()
    var P: TestPage "LT PHM Card NoLink"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin C.Log(Format(P.Next())); Commit(); Error('ran'); end; C.After('Next');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('E_NoLink_Next', 'E(H1/10000=typed,) V;|type;Yes;|Next;MR;TM;QC(OK);HC;|Close(H1/10000=typed,);');
    end;

    [Test]
    procedure E_NoLink_Previous()
    var P: TestPage "LT PHM Card NoLink"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin C.Log(Format(P.GoToKey('H2'))); Commit(); Error('ran'); end; C.After('pre');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin C.Log(Format(P.Previous())); Commit(); Error('ran'); end; C.After('Previous');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('E_NoLink_Previous', 'E(H1/10000=typed,) Yes;|pre;V;|type;Yes;|Previous;MR;TM;QC(OK);HC;|Close(H1/10000=typed,);');
    end;

    [Test]
    procedure E_NoLink_First()
    var P: TestPage "LT PHM Card NoLink"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin C.Log(Format(P.GoToKey('H2'))); Commit(); Error('ran'); end; C.After('pre');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin C.Log(Format(P.First())); Commit(); Error('ran'); end; C.After('First');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('E_NoLink_First', 'E(H1/10000=typed,) Yes;|pre;V;|type;Yes;|First;MR;TM;QC(OK);HC;|Close(H1/10000=typed,);');
    end;

    [Test]
    procedure E_NoLink_Filter()
    var P: TestPage "LT PHM Card NoLink"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Filter.SetFilter("Code", 'H2'); Commit(); Error('ran'); end; C.After('Filter');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('E_NoLink_Filter', 'E(H1/10000=typed,) V;|type;|Filter;MR;TM;QC(OK);HC;|Close(H1/10000=typed,);');
    end;

    [Test]
    procedure E_NoLink_New()
    var P: TestPage "LT PHM Card NoLink"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.New(); Commit(); Error('ran'); end; C.After('New');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('E_NoLink_New', 'E(H1/10000=typed,) V;|type;|New;MR;TM;QC(OK);HC;|Close(H1/10000=typed,);');
    end;

    [Test]
    procedure E_NoLink_SameRecord()
    var P: TestPage "LT PHM Card NoLink"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin H.Get('H1'); P.GoToRecord(H); Commit(); Error('ran'); end; C.After('SameRecord');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('E_NoLink_SameRecord', 'E(H1/10000=typed,) V;|type;|SameRecord;MR;TM;QC(OK);HC;|Close(H1/10000=typed,);');
    end;

    [Test]
    procedure E_NoLink_newRow_GoToRecord()
    var P: TestPage "LT PHM Card NoLink"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin P.Lines.New(); P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin H.Get('H2'); P.GoToRecord(H); Commit(); Error('ran'); end; C.After('GoToRecord');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('E_NoLink_newRow_GoToRecord', 'E(/15000=typed,) NR;V;|type;|GoToRecord;IR;TI;QC(OK);HC;|Close(/15000=typed,);');
    end;

    [Test]
    procedure E_Reporter_Card()
    var P: TestPage "LT PHM Card"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin H.Get('H1'); P.GoToRecord(H); Commit(); Error('ran'); end; C.After('goto');
        asserterror begin C.Log(Format(P.Lines.First())); Commit(); Error('ran'); end; C.After('first');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('E_Reporter_Card', 'E(H1/10000=typed,) |goto;Yes;|first;V;|type;MR;TM;QC(OK);HC;|Close(H1/10000=typed,);');
    end;

    [Test]
    procedure E_Reporter_Doc()
    var P: TestPage "LT PHM Doc"; C: Codeunit "LT PHM Ctl"; H: Record "LT PHM Head";
    begin
        Setup('');
        asserterror begin P.OpenEdit(); Commit(); Error('ran'); end; C.After('open');
        asserterror begin H.Get('H1'); P.GoToRecord(H); Commit(); Error('ran'); end; C.After('goto');
        asserterror begin C.Log(Format(P.Lines.First())); Commit(); Error('ran'); end; C.After('first');
        asserterror begin P.Lines.NoteCtl.SetValue('typed'); Commit(); Error('ran'); end; C.After('type');
        asserterror begin P.Close(); Commit(); Error('ran'); end; C.After('Close');
        Done('E_Reporter_Doc', 'E(H1/10000=typed,) |goto;Yes;|first;V;|type;MR;TM;QC(OK);HC;|Close(H1/10000=typed,);');
    end;
}
