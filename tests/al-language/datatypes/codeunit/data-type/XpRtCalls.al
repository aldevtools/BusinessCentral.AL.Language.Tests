// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), System Application codeunit "Temp Blob"; tables 50302-50303, codeunits 50368-50370, xmlports 51300-51399, test codeunit 50363
// local object: the root and linked line trigger bodies, run forms and head sets of an Xml export are what is under test.
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (standalone extension first, then this file); every literal asserted below is what
//   those tiers produced, identical on all three. The corpus CI matrix checks the three versions again. Al-runner issue 6924, runner pull request 10570
//   (XmlPort export, root with linked lines, trigger bodies run on export).
//   Ports: Format = Xml, FormatEvaluate = Legacy, Direction = Export, no request page; root table element MaxOccurs = Once and MinOccurs = Zero on
//   XP RT Head with the text elements SenderID and DocumentNumber (MinOccurs = Once, MaxOccurs = Once), a linked line table element on XP RT Line
//   (LinkFields = "Head No." = field("No.")) with the text elements Reference and Status; each port exists in UTF-16 (no Encoding, "XP RT U16 ...")
//   and in UTF-8 (Encoding = UTF8, "XP RT Utf8 ..."). Documents are read back in the port's encoding and joined with |.
//   Data: heads H01 .. H40 (H01 lines 10 and 20, H02 no line, H03 line 10, H04 lines 10, 20 and 30, H05 lines 10 and 15 with another head version).
// Facts: Codeunit.Run(Codeunit::"XP RT Helper") and Helper.Touch() inside the root trigger run once, inside the line trigger once per line (two for H01,
//   none for H02, whose empty line element has no trigger run); a WorkDate set by the helper is read by the trigger that follows in the same export;
//   a row the helper inserts is in the caller's transaction (it is counted by the caller and rolled back by a following asserterror) and neither
//   call commits the caller's earlier insert (marks after rollback 0). A helper error makes Xmlport.Export return false with the text
//   "Could not process node Document. The following error occurred: helper failed" (node Line when the line trigger called it); the caller's
//   row is still there afterwards. Record.Validate on a local record runs the field's OnValidate trigger, runs nothing for a field without a
//   callback and runs the OnAfterValidateEvent subscriber, each time the trigger runs (root: once per head, line: once per line).
// BC versions: 27, 28, 29

table 50303 "XP RT VRec"
{
    // local object: a record whose Name field has an OnValidate trigger and whose Region field has an OnAfterValidateEvent subscriber.
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30])
        {
            trigger OnValidate()
            var
                Log: Codeunit "XP RT Log";
            begin
                Log.Add('name');
                Name := UpperCase(Name);
                Note := 'T';
            end;
        }
        field(3; Note; Text[30]) { }
        field(4; Region; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 50368 "XP RT Log"
{
    // local object: what ran, and what the helper does when it runs (Mode).
    SingleInstance = true;

    var
        Entries: Text;
        HelperMode: Integer;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure GetAll(): Text
    begin
        exit(Entries);
    end;

    procedure Wipe()
    begin
        Entries := '';
        HelperMode := 0;
    end;

    procedure SetMode(NewMode: Integer)
    begin
        HelperMode := NewMode;
    end;

    procedure Mode(): Integer
    begin
        exit(HelperMode);
    end;
}

codeunit 50369 "XP RT Helper"
{
    // local object: Mode 0 logs, 1 sets WorkDate, 2 inserts a row of XP RT Mark, 3 raises an error.
    trigger OnRun()
    begin
        Execute();
    end;

    procedure Touch()
    begin
        Execute();
    end;

    local procedure Execute()
    var
        Log: Codeunit "XP RT Log";
        Mark: Record "XP RT Mark";
    begin
        Log.Add('helper');
        case Log.Mode() of
            1:
                WorkDate(DMY2Date(5, 3, 2031));
            2:
                begin
                    Mark.Entry := 100 + Mark.Count();
                    Mark.Insert();
                end;
            3:
                Error('helper failed');
        end;
    end;
}

codeunit 50370 "XP RT Region Sub"
{
    // local object: the subscriber of the Region field of XP RT VRec.
    [EventSubscriber(ObjectType::Table, Database::"XP RT VRec", 'OnAfterValidateEvent', 'Region', false, false)]
    local procedure OnAfterValidateRegion(var Rec: Record "XP RT VRec"; var xRec: Record "XP RT VRec"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XP RT Log";
    begin
        Log.Add('sub');
        Rec.Region := UpperCase(Rec.Region);
        Rec.Note := 'S';
    end;
}

codeunit 50363 "XP RT Calls"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Seed: Codeunit "XP RT Seed";
        Exp: Codeunit "XP RT Export";

    [Test]
    procedure Call_Utf16_CuRunRoot_Mode0()
    // XP RT U16 CuRunRoot: the helper log only while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(0);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 CuRunRoot", Head, true));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>2030-01-01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf16_CuRunRoot_Mode1()
    // XP RT U16 CuRunRoot: the helper sets WorkDate while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(1);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 CuRunRoot", Head, true));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>2031-03-05</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf16_CuRunRoot_Mode2()
    // XP RT U16 CuRunRoot: the helper inserts a Mark row while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(2);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 CuRunRoot", Head, true));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>2030-01-01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;');
        Observer.Expect('marks', '2');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf16_CuRunRoot_Mode3()
    // XP RT U16 CuRunRoot: the helper raises an error while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(3);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 CuRunRoot", Head, true));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', 'ERROR: Could not process node Document. The following error occurred: helper failed');
        Observer.Expect('log', 'helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf16_CuRunLine_Mode0()
    // XP RT U16 CuRunLine: the helper log only while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(0);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 CuRunLine", Head, true));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/2030-01-01</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/2030-01-01</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf16_CuRunLine_Mode1()
    // XP RT U16 CuRunLine: the helper sets WorkDate while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(1);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 CuRunLine", Head, true));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/2031-03-05</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/2031-03-05</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf16_CuRunLine_Mode2()
    // XP RT U16 CuRunLine: the helper inserts a Mark row while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(2);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 CuRunLine", Head, true));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/2030-01-01</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/2030-01-01</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;helper;');
        Observer.Expect('marks', '3');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf16_CuRunLine_Mode3()
    // XP RT U16 CuRunLine: the helper raises an error while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(3);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 CuRunLine", Head, true));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', 'ERROR: Could not process node Line. The following error occurred: helper failed');
        Observer.Expect('log', 'helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf16_ProcRoot_Mode0()
    // XP RT U16 ProcRoot: the helper log only while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(0);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 ProcRoot", Head, true));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>2030-01-01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf16_ProcRoot_Mode1()
    // XP RT U16 ProcRoot: the helper sets WorkDate while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(1);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 ProcRoot", Head, true));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>2031-03-05</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf16_ProcRoot_Mode2()
    // XP RT U16 ProcRoot: the helper inserts a Mark row while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(2);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 ProcRoot", Head, true));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>2030-01-01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;');
        Observer.Expect('marks', '2');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf16_ProcRoot_Mode3()
    // XP RT U16 ProcRoot: the helper raises an error while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(3);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 ProcRoot", Head, true));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', 'ERROR: Could not process node Document. The following error occurred: helper failed');
        Observer.Expect('log', 'helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf16_ProcLine_Mode0()
    // XP RT U16 ProcLine: the helper log only while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(0);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 ProcLine", Head, true));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/2030-01-01</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/2030-01-01</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf16_ProcLine_Mode1()
    // XP RT U16 ProcLine: the helper sets WorkDate while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(1);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 ProcLine", Head, true));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/2031-03-05</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/2031-03-05</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf16_ProcLine_Mode2()
    // XP RT U16 ProcLine: the helper inserts a Mark row while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(2);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 ProcLine", Head, true));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/2030-01-01</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/2030-01-01</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;helper;');
        Observer.Expect('marks', '3');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf16_ProcLine_Mode3()
    // XP RT U16 ProcLine: the helper raises an error while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(3);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 ProcLine", Head, true));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', 'ERROR: Could not process node Line. The following error occurred: helper failed');
        Observer.Expect('log', 'helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Utf16_ValTrigRoot()
    // XP RT U16 ValTrigRoot: heads H01 (two lines) and H02 (none) alone; what ran.
    var
        Head: Record "XP RT Head";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 ValTrigRoot", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 ValTrigRoot", Head, true));
        Observer.Observe('log', Log.GetAll());
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>ABC/T</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>ABC/T</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'name;name;');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Utf16_ValNoneRoot()
    // XP RT U16 ValNoneRoot: heads H01 (two lines) and H02 (none) alone; what ran.
    var
        Head: Record "XP RT Head";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 ValNoneRoot", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 ValNoneRoot", Head, true));
        Observer.Observe('log', Log.GetAll());
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>/abc</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>/abc</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Utf16_ValSubRoot()
    // XP RT U16 ValSubRoot: heads H01 (two lines) and H02 (none) alone; what ran.
    var
        Head: Record "XP RT Head";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 ValSubRoot", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 ValSubRoot", Head, true));
        Observer.Observe('log', Log.GetAll());
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>ABC/S</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>ABC/S</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'sub;sub;');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Utf16_ValTrigLine()
    // XP RT U16 ValTrigLine: heads H01 (two lines) and H02 (none) alone; what ran.
    var
        Head: Record "XP RT Head";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 ValTrigLine", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 ValTrigLine", Head, true));
        Observer.Observe('log', Log.GetAll());
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>ABC/T/10</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>ABC/T/20</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'name;name;');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf8_CuRunRoot_Mode0()
    // XP RT Utf8 CuRunRoot: the helper log only while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(0);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 CuRunRoot", Head, false));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>2030-01-01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf8_CuRunRoot_Mode1()
    // XP RT Utf8 CuRunRoot: the helper sets WorkDate while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(1);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 CuRunRoot", Head, false));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>2031-03-05</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf8_CuRunRoot_Mode2()
    // XP RT Utf8 CuRunRoot: the helper inserts a Mark row while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(2);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 CuRunRoot", Head, false));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>2030-01-01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;');
        Observer.Expect('marks', '2');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf8_CuRunRoot_Mode3()
    // XP RT Utf8 CuRunRoot: the helper raises an error while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(3);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 CuRunRoot", Head, false));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', 'ERROR: Could not process node Document. The following error occurred: helper failed');
        Observer.Expect('log', 'helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf8_CuRunLine_Mode0()
    // XP RT Utf8 CuRunLine: the helper log only while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(0);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 CuRunLine", Head, false));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/2030-01-01</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/2030-01-01</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf8_CuRunLine_Mode1()
    // XP RT Utf8 CuRunLine: the helper sets WorkDate while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(1);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 CuRunLine", Head, false));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/2031-03-05</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/2031-03-05</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf8_CuRunLine_Mode2()
    // XP RT Utf8 CuRunLine: the helper inserts a Mark row while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(2);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 CuRunLine", Head, false));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/2030-01-01</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/2030-01-01</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;helper;');
        Observer.Expect('marks', '3');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf8_CuRunLine_Mode3()
    // XP RT Utf8 CuRunLine: the helper raises an error while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(3);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 CuRunLine", Head, false));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', 'ERROR: Could not process node Line. The following error occurred: helper failed');
        Observer.Expect('log', 'helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf8_ProcRoot_Mode0()
    // XP RT Utf8 ProcRoot: the helper log only while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(0);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 ProcRoot", Head, false));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>2030-01-01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf8_ProcRoot_Mode1()
    // XP RT Utf8 ProcRoot: the helper sets WorkDate while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(1);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 ProcRoot", Head, false));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>2031-03-05</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf8_ProcRoot_Mode2()
    // XP RT Utf8 ProcRoot: the helper inserts a Mark row while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(2);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 ProcRoot", Head, false));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>2030-01-01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;');
        Observer.Expect('marks', '2');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf8_ProcRoot_Mode3()
    // XP RT Utf8 ProcRoot: the helper raises an error while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(3);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 ProcRoot", Head, false));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', 'ERROR: Could not process node Document. The following error occurred: helper failed');
        Observer.Expect('log', 'helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf8_ProcLine_Mode0()
    // XP RT Utf8 ProcLine: the helper log only while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(0);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 ProcLine", Head, false));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/2030-01-01</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/2030-01-01</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf8_ProcLine_Mode1()
    // XP RT Utf8 ProcLine: the helper sets WorkDate while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(1);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 ProcLine", Head, false));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/2031-03-05</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/2031-03-05</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf8_ProcLine_Mode2()
    // XP RT Utf8 ProcLine: the helper inserts a Mark row while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(2);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 ProcLine", Head, false));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/2030-01-01</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/2030-01-01</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'helper;helper;');
        Observer.Expect('marks', '3');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Call_Utf8_ProcLine_Mode3()
    // XP RT Utf8 ProcLine: the helper raises an error while the caller has an inserted Mark row; doc, what ran, the Mark rows and the Mark rows after a rolled back asserterror.
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Log.SetMode(3);
        WorkDate(DMY2Date(1, 1, 2030));
        Mark.DeleteAll();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 ProcLine", Head, false));
        Observer.Observe('log', Log.GetAll());
        Observer.Observe('marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('marks after rollback', Format(Mark.Count()));
        Mark.DeleteAll();
        Commit();
        WorkDate(0D);
        Observer.Expect('doc', 'ERROR: Could not process node Line. The following error occurred: helper failed');
        Observer.Expect('log', 'helper;');
        Observer.Expect('marks', '1');
        Observer.Expect('marks after rollback', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Utf8_ValTrigRoot()
    // XP RT Utf8 ValTrigRoot: heads H01 (two lines) and H02 (none) alone; what ran.
    var
        Head: Record "XP RT Head";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 ValTrigRoot", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 ValTrigRoot", Head, false));
        Observer.Observe('log', Log.GetAll());
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>ABC/T</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>ABC/T</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'name;name;');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Utf8_ValNoneRoot()
    // XP RT Utf8 ValNoneRoot: heads H01 (two lines) and H02 (none) alone; what ran.
    var
        Head: Record "XP RT Head";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 ValNoneRoot", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 ValNoneRoot", Head, false));
        Observer.Observe('log', Log.GetAll());
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>/abc</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>/abc</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Utf8_ValSubRoot()
    // XP RT Utf8 ValSubRoot: heads H01 (two lines) and H02 (none) alone; what ran.
    var
        Head: Record "XP RT Head";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 ValSubRoot", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 ValSubRoot", Head, false));
        Observer.Observe('log', Log.GetAll());
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>ABC/S</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>ABC/S</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'sub;sub;');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Utf8_ValTrigLine()
    // XP RT Utf8 ValTrigLine: heads H01 (two lines) and H02 (none) alone; what ran.
    var
        Head: Record "XP RT Head";
        Log: Codeunit "XP RT Log";
    begin
        Log.Wipe();
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 ValTrigLine", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 ValTrigLine", Head, false));
        Observer.Observe('log', Log.GetAll());
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>ABC/T/10</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>ABC/T/20</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('log', 'name;name;');
        Observer.Verify();
    end;

}

xmlport 51354 "XP RT U16 CuRunRoot"
{
    // local object: Utf16, root calls Codeunit.Run(Codeunit::"XP RT Helper"), then reads WorkDate.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;

    schema
    {
        tableelement(Document; "XP RT Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Codeunit.Run(Codeunit::"XP RT Helper");
                DocumentNumber := Format(WorkDate(), 0, '<Year4>-<Month,2>-<Day,2>');
            end;
        }
    }
}

xmlport 51355 "XP RT U16 CuRunLine"
{
    // local object: Utf16, line calls Codeunit.Run(Codeunit::"XP RT Helper"), then reads WorkDate.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;

    schema
    {
        tableelement(Document; "XP RT Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                begin
                    Codeunit.Run(Codeunit::"XP RT Helper");
                    Reference := Format(Line."Line No.") + '/' + Format(WorkDate(), 0, '<Year4>-<Month,2>-<Day,2>');
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51356 "XP RT U16 ProcRoot"
{
    // local object: Utf16, root calls Helper.Touch() of codeunit XP RT Helper, then reads WorkDate.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;

    schema
    {
        tableelement(Document; "XP RT Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            var
                Helper: Codeunit "XP RT Helper";
            begin
                Helper.Touch();
                DocumentNumber := Format(WorkDate(), 0, '<Year4>-<Month,2>-<Day,2>');
            end;
        }
    }
}

xmlport 51357 "XP RT U16 ProcLine"
{
    // local object: Utf16, line calls Helper.Touch() of codeunit XP RT Helper, then reads WorkDate.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;

    schema
    {
        tableelement(Document; "XP RT Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                var
                    Helper: Codeunit "XP RT Helper";
                begin
                    Helper.Touch();
                    Reference := Format(Line."Line No.") + '/' + Format(WorkDate(), 0, '<Year4>-<Month,2>-<Day,2>');
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51358 "XP RT U16 ValTrigRoot"
{
    // local object: Utf16, root validates field Name of a local record: OnValidate sets Name to upper case and Note.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;

    schema
    {
        tableelement(Document; "XP RT Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            var
                V: Record "XP RT VRec";
            begin
                V.Init();
                V."No." := 'X';
                V.Validate(Name, 'abc');
                DocumentNumber := V.Name + '/' + V.Note;
            end;
        }
    }
}

xmlport 51359 "XP RT U16 ValNoneRoot"
{
    // local object: Utf16, root validates field Note of a local record: no OnValidate trigger, no subscriber.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;

    schema
    {
        tableelement(Document; "XP RT Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            var
                V: Record "XP RT VRec";
            begin
                V.Init();
                V."No." := 'X';
                V.Validate(Note, 'abc');
                DocumentNumber := V.Name + '/' + V.Note;
            end;
        }
    }
}

xmlport 51360 "XP RT U16 ValSubRoot"
{
    // local object: Utf16, root validates field Region of a local record: no OnValidate trigger, an OnAfterValidateEvent subscriber.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;

    schema
    {
        tableelement(Document; "XP RT Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            var
                V: Record "XP RT VRec";
            begin
                V.Init();
                V."No." := 'X';
                V.Validate(Region, 'abc');
                DocumentNumber := V.Region + '/' + V.Note;
            end;
        }
    }
}

xmlport 51361 "XP RT U16 ValTrigLine"
{
    // local object: Utf16, line validates field Name of a local record: OnValidate sets Name to upper case and Note.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;

    schema
    {
        tableelement(Document; "XP RT Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                var
                    V: Record "XP RT VRec";
                begin
                    V.Init();
                    V."No." := 'X';
                    V.Validate(Name, 'abc');
                    Reference := V.Name + '/' + V.Note + '/' + Format(Line."Line No.");
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51368 "XP RT Utf8 CuRunRoot"
{
    // local object: Utf8, root calls Codeunit.Run(Codeunit::"XP RT Helper"), then reads WorkDate.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP RT Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Codeunit.Run(Codeunit::"XP RT Helper");
                DocumentNumber := Format(WorkDate(), 0, '<Year4>-<Month,2>-<Day,2>');
            end;
        }
    }
}

xmlport 51369 "XP RT Utf8 CuRunLine"
{
    // local object: Utf8, line calls Codeunit.Run(Codeunit::"XP RT Helper"), then reads WorkDate.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP RT Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                begin
                    Codeunit.Run(Codeunit::"XP RT Helper");
                    Reference := Format(Line."Line No.") + '/' + Format(WorkDate(), 0, '<Year4>-<Month,2>-<Day,2>');
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51370 "XP RT Utf8 ProcRoot"
{
    // local object: Utf8, root calls Helper.Touch() of codeunit XP RT Helper, then reads WorkDate.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP RT Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            var
                Helper: Codeunit "XP RT Helper";
            begin
                Helper.Touch();
                DocumentNumber := Format(WorkDate(), 0, '<Year4>-<Month,2>-<Day,2>');
            end;
        }
    }
}

xmlport 51371 "XP RT Utf8 ProcLine"
{
    // local object: Utf8, line calls Helper.Touch() of codeunit XP RT Helper, then reads WorkDate.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP RT Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                var
                    Helper: Codeunit "XP RT Helper";
                begin
                    Helper.Touch();
                    Reference := Format(Line."Line No.") + '/' + Format(WorkDate(), 0, '<Year4>-<Month,2>-<Day,2>');
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51372 "XP RT Utf8 ValTrigRoot"
{
    // local object: Utf8, root validates field Name of a local record: OnValidate sets Name to upper case and Note.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP RT Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            var
                V: Record "XP RT VRec";
            begin
                V.Init();
                V."No." := 'X';
                V.Validate(Name, 'abc');
                DocumentNumber := V.Name + '/' + V.Note;
            end;
        }
    }
}

xmlport 51373 "XP RT Utf8 ValNoneRoot"
{
    // local object: Utf8, root validates field Note of a local record: no OnValidate trigger, no subscriber.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP RT Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            var
                V: Record "XP RT VRec";
            begin
                V.Init();
                V."No." := 'X';
                V.Validate(Note, 'abc');
                DocumentNumber := V.Name + '/' + V.Note;
            end;
        }
    }
}

xmlport 51374 "XP RT Utf8 ValSubRoot"
{
    // local object: Utf8, root validates field Region of a local record: no OnValidate trigger, an OnAfterValidateEvent subscriber.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP RT Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            var
                V: Record "XP RT VRec";
            begin
                V.Init();
                V."No." := 'X';
                V.Validate(Region, 'abc');
                DocumentNumber := V.Region + '/' + V.Note;
            end;
        }
    }
}

xmlport 51375 "XP RT Utf8 ValTrigLine"
{
    // local object: Utf8, line validates field Name of a local record: OnValidate sets Name to upper case and Note.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP RT Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                var
                    V: Record "XP RT VRec";
                begin
                    V.Init();
                    V."No." := 'X';
                    V.Validate(Name, 'abc');
                    Reference := V.Name + '/' + V.Note + '/' + Format(Line."Line No.");
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}
