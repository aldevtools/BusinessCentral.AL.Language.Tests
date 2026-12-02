// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-init-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 95628 (lines), 95629 (log), test codeunit 95631
// Probe (al-runner issue 7000): Init on a record that a SetLoadFields fetch filled partially, then a new primary key, Validate of fields
//   whose OnValidate reads and writes fields that were not loaded, and Insert(true). With and without SetLoadFields() before Init, with the
//   key kept, a direct read of a not-loaded field after Init, AreFieldsLoaded after Init, and a plain Insert after Init.
//   Facts: the field values after Init, what the OnValidate and OnInsert triggers read, the rows stored afterwards.
// Result (BC 29.0, corpus CI): after Init, the fields that the SetLoadFields fetch did not load hold their initial values (InitValue or
//   blank), never the fetched row's: with or without SetLoadFields() before Init, with the key kept or changed, read directly or in
//   OnValidate and OnInsert. AreFieldsLoaded after Init: No for a not-loaded field (also after reading it), Yes for the key. Insert stores
//   the new row with those values; the fetched rows stay unchanged.
// BC versions: 27, 28, 29

table 95628 "LT R7000 Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Document Type"; Option) { OptionMembers = Quote,"Order"; }
        field(3; "Document No."; Code[20]) { }
        field(4; "Line No."; Integer) { }
        field(5; Type; Option)
        {
            OptionMembers = " ",Item,Resource;

            trigger OnValidate()
            var
                Log: Record "LT R7000 Log";
            begin
                Log.Add('Type validate: No=' + "No." + ' Descr=' + Description + ' Qty=' + Format(Quantity) + ' Note=' + Note);
                "No." := '';
            end;
        }
        field(6; "No."; Code[20])
        {
            trigger OnValidate()
            var
                Log: Record "LT R7000 Log";
            begin
                Log.Add('No validate: Descr=' + Description + ' Qty=' + Format(Quantity) + ' Amount=' + Format(Amount) + ' Note=' + Note);
                Description := 'Item ' + "No.";
                Amount := Quantity * 10;
            end;
        }
        field(7; Description; Text[50]) { }
        field(8; Quantity; Decimal) { InitValue = 1; }
        field(9; Amount; Decimal) { }
        field(10; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Document Type", "Document No.", "Line No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Record "LT R7000 Log";
    begin
        Log.Add('insert: ' + Dump());
    end;

    procedure Dump(): Text
    begin
        exit(Format("Document Type") + '/' + "Document No." + '/' + Format("Line No.") + ' Type=' + Format(Type) + ' No=' + "No." +
            ' Descr=' + Description + ' Qty=' + Format(Quantity) + ' Amount=' + Format(Amount) + ' Note=' + Note);
    end;
}

table 95629 "LT R7000 Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Seq; Integer) { AutoIncrement = true; }
        field(2; Msg; Text[250]) { }
    }

    keys
    {
        key(PK; Seq) { Clustered = true; }
    }

    procedure Add(Text: Text)
    var
        Log: Record "LT R7000 Log";
    begin
        Log.Init();
        Log.Seq := 0;
        Log.Msg := CopyStr(Text, 1, MaxStrLen(Log.Msg));
        Log.Insert();
    end;

    procedure Dump(): Text
    var
        Log: Record "LT R7000 Log";
        Result: Text;
    begin
        if Log.FindSet() then
            repeat
                Result += Log.Msg + ';';
            until Log.Next() = 0;
        exit(Result);
    end;
}

codeunit 95631 "LT R7000 Init After LoadFields"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Line: Record "LT R7000 Line";
        Log: Record "LT R7000 Log";
    begin
        Line.DeleteAll();
        Log.DeleteAll();
        AddLine(10000, 'old10', 5, 'n10');
        AddLine(20000, 'old20', 7, 'n20');
    end;

    local procedure AddLine(LineNo: Integer; Descr: Text[50]; Qty: Decimal; Note: Text[30])
    var
        Line: Record "LT R7000 Line";
    begin
        Line.Init();
        Line."Document Type" := Line."Document Type"::"Order";
        Line."Document No." := 'D1';
        Line."Line No." := LineNo;
        Line.Type := Line.Type::Resource;
        Line."No." := 'R1';
        Line.Description := Descr;
        Line.Quantity := Qty;
        Line.Amount := Qty * 10;
        Line.Note := Note;
        Line.Insert();
    end;

    local procedure Rows(): Text
    var
        Line: Record "LT R7000 Line";
        Result: Text;
    begin
        if Line.FindSet() then
            repeat
                Result += Line.Dump() + ';';
            until Line.Next() = 0;
        exit(Result);
    end;

    local procedure FetchLast(var Line: Record "LT R7000 Line"): Integer
    begin
        Line.SetLoadFields("Line No.");
        Line.SetRange("Document Type", Line."Document Type"::"Order");
        Line.SetRange("Document No.", 'D1');
        if Line.FindLast() then
            exit(Line."Line No.");
    end;

    [Test]
    procedure Init_AfterLoadFieldsReset_NewKey_Validate_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        Line: Record "LT R7000 Line";
        Log: Record "LT R7000 Log";
        LineNo: Integer;
    begin
        Seed();
        LineNo := FetchLast(Line);
        Line.SetLoadFields();
        LineNo += 10000;
        Line.Init();
        Observer.Observe('after init', Line.Dump());
        Line."Document Type" := Line."Document Type"::"Order";
        Line."Document No." := 'D1';
        Line."Line No." := LineNo;
        Observer.Observe('after key', Line.Dump());
        Line.Validate(Type, Line.Type::Item);
        Line.Validate("No.", 'I1');
        Observer.Observe('after validate', Line.Dump());
        Line.Insert(true);
        Observer.Observe('log', Log.Dump());
        Observer.Observe('rows', Rows());
        Observer.Expect('after init', 'Order/D1/20000 Type=  No= Descr= Qty=1 Amount=0 Note=');
        Observer.Expect('after key', 'Order/D1/30000 Type=  No= Descr= Qty=1 Amount=0 Note=');
        Observer.Expect('after validate', 'Order/D1/30000 Type=Item No=I1 Descr=Item I1 Qty=1 Amount=10 Note=');
        Observer.Expect('log', 'Type validate: No= Descr= Qty=1 Note=;No validate: Descr= Qty=1 Amount=0 Note=;insert: Order/D1/30000 Type=Item No=I1 Descr=Item I1 Qty=1 Amount=10 Note=;');
        Observer.Expect('rows', 'Order/D1/10000 Type=Resource No=R1 Descr=old10 Qty=5 Amount=50 Note=n10;Order/D1/20000 Type=Resource No=R1 Descr=old20 Qty=7 Amount=70 Note=n20;Order/D1/30000 Type=Item No=I1 Descr=Item I1 Qty=1 Amount=10 Note=;');
        Observer.Verify();
    end;

    [Test]
    procedure Init_StillPartial_NewKey_Validate_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        Line: Record "LT R7000 Line";
        Log: Record "LT R7000 Log";
        LineNo: Integer;
    begin
        Seed();
        LineNo := FetchLast(Line);
        LineNo += 10000;
        Line.Init();
        Observer.Observe('after init', Line.Dump());
        Line."Line No." := LineNo;
        Line.Validate(Type, Line.Type::Item);
        Line.Validate("No.", 'I1');
        Line.Insert(true);
        Observer.Observe('log', Log.Dump());
        Observer.Observe('rows', Rows());
        Observer.Expect('after init', 'Order/D1/20000 Type=  No= Descr= Qty=1 Amount=0 Note=');
        Observer.Expect('log', 'Type validate: No= Descr= Qty=1 Note=;No validate: Descr= Qty=1 Amount=0 Note=;insert: Order/D1/30000 Type=Item No=I1 Descr=Item I1 Qty=1 Amount=10 Note=;');
        Observer.Expect('rows', 'Order/D1/10000 Type=Resource No=R1 Descr=old10 Qty=5 Amount=50 Note=n10;Order/D1/20000 Type=Resource No=R1 Descr=old20 Qty=7 Amount=70 Note=n20;Order/D1/30000 Type=Item No=I1 Descr=Item I1 Qty=1 Amount=10 Note=;');
        Observer.Verify();
    end;

    [Test]
    procedure Init_AfterLoadFields_KeyKept_Reads()
    var
        Observer: Codeunit "Probe Observer";
        Line: Record "LT R7000 Line";
    begin
        Seed();
        FetchLast(Line);
        Line.Init();
        Observer.Observe('note loaded after init', Format(Line.AreFieldsLoaded(Note)));
        Observer.Observe('line no loaded after init', Format(Line.AreFieldsLoaded("Line No.")));
        Observer.Observe('after init', Line.Dump());
        Observer.Observe('note loaded after read', Format(Line.AreFieldsLoaded(Note)));
        Observer.Observe('rows', Rows());
        Observer.Expect('note loaded after init', 'No');
        Observer.Expect('line no loaded after init', 'Yes');
        Observer.Expect('after init', 'Order/D1/20000 Type=  No= Descr= Qty=1 Amount=0 Note=');
        Observer.Expect('note loaded after read', 'No');
        Observer.Expect('rows', 'Order/D1/10000 Type=Resource No=R1 Descr=old10 Qty=5 Amount=50 Note=n10;Order/D1/20000 Type=Resource No=R1 Descr=old20 Qty=7 Amount=70 Note=n20;');
        Observer.Verify();
    end;

    [Test]
    procedure Init_AfterLoadFields_NewKey_DirectRead()
    var
        Observer: Codeunit "Probe Observer";
        Line: Record "LT R7000 Line";
    begin
        Seed();
        FetchLast(Line);
        Line.Init();
        Line."Line No." := 30000;
        Observer.Observe('note', Line.Note);
        Observer.Observe('qty', Format(Line.Quantity));
        Observer.Observe('descr', Line.Description);
        Observer.Expect('note', '');
        Observer.Expect('qty', '1');
        Observer.Expect('descr', '');
        Observer.Verify();
    end;

    [Test]
    procedure Init_AfterLoadFields_NewKey_PlainInsert()
    var
        Observer: Codeunit "Probe Observer";
        Line: Record "LT R7000 Line";
        Log: Record "LT R7000 Log";
    begin
        Seed();
        FetchLast(Line);
        Line.Init();
        Line."Line No." := 30000;
        Line.Insert();
        Observer.Observe('log', Log.Dump());
        Observer.Observe('rows', Rows());
        Observer.Expect('log', '');
        Observer.Expect('rows', 'Order/D1/10000 Type=Resource No=R1 Descr=old10 Qty=5 Amount=50 Note=n10;Order/D1/20000 Type=Resource No=R1 Descr=old20 Qty=7 Amount=70 Note=n20;Order/D1/30000 Type=  No= Descr= Qty=1 Amount=0 Note=;');
        Observer.Verify();
    end;

    [Test]
    procedure Init_AfterLoadFields_NewKey_AssignNotLoaded_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        Line: Record "LT R7000 Line";
        Log: Record "LT R7000 Log";
    begin
        Seed();
        FetchLast(Line);
        Line.SetLoadFields();
        Line.Init();
        Line."Line No." := 30000;
        Line.Note := 'new';
        Line.Validate("No.", 'I2');
        Line.Insert(true);
        Observer.Observe('log', Log.Dump());
        Observer.Observe('rows', Rows());
        Observer.Expect('log', 'No validate: Descr= Qty=1 Amount=0 Note=new;insert: Order/D1/30000 Type=  No=I2 Descr=Item I2 Qty=1 Amount=10 Note=new;');
        Observer.Expect('rows', 'Order/D1/10000 Type=Resource No=R1 Descr=old10 Qty=5 Amount=50 Note=n10;Order/D1/20000 Type=Resource No=R1 Descr=old20 Qty=7 Amount=70 Note=n20;Order/D1/30000 Type=  No=I2 Descr=Item I2 Qty=1 Amount=10 Note=new;');
        Observer.Verify();
    end;

    local procedure Prep()
    var
        Rec: Record "LT DbT Sys";
        Cp: Record "LT DbT Sys Copy";
    begin
        Rec.DeleteAll(false);
        Cp.DeleteAll(false);
    end;

    local procedure Add(Id: Integer; Name: Text)
    var
        Rec: Record "LT DbT Sys";
    begin
        Rec.Init();
        Rec.Id := Id;
        Rec.Name := CopyStr(Name, 1, 30);
        Rec.Insert(true);
    end;

    [Test]
    procedure Init_ClearsSystemFields()
    var
        A: Record "LT DbT Sys";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1, 'a');
        A.Get(1);
        A.Init();
        Observer.Observe('systemid null after init', Format(IsNullGuid(A.SystemId)));
        Observer.Observe('created at zero after init', Format(A.SystemCreatedAt = 0DT));
        Observer.Observe('modified at zero after init', Format(A.SystemModifiedAt = 0DT));
        Observer.Observe('id after init', Format(A.Id));
        Observer.Expect('systemid null after init', 'Yes');
        Observer.Expect('created at zero after init', 'Yes');
        Observer.Expect('modified at zero after init', 'Yes');
        Observer.Expect('id after init', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Init_AllGlobalKinds()
    var
        Row: Record "PW TG Row";
    begin
        Row.SetAll();
        Row.Init();
        Observer.Observe('after_init', Row.Describe());
        Observer.Expect('after_init', 'globals[C=7 T=tag F=Yes D=1.5 L=2 Dict=1 Inner=inner Opt=C]');
        Observer.Verify();
    end;

    var
        Observer: Codeunit "Probe Observer";
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Init() does NOT reset primary key, but DOES reset non-PK fields ─────────

    [Test]
    procedure Init_On_Gotten_Record_PKSurvives_NonPKReset()
    var
        Rec: Record "ALT Universal";
        Rec2: Record "ALT Universal";
    begin
        Initialize();
        // Insert record with Entry No 1
        Rec."Entry No." := 1;
        Rec."Integer Field" := 99;
        Rec.Insert();
        // Get the record
        Rec.Get(1);
        // Call Init() — BC documentation: "Keys and timestamps are not initialized."
        Rec.Init();
        // Primary key field MUST survive Init() — BC docs explicitly state keys are NOT initialized
        Assert.AreEqual(1, Rec."Entry No.", 'Record.Init() must NOT reset the primary key — keys survive Init() per BC docs');
        // Non-PK fields must be reset to defaults
        Assert.AreEqual(0, Rec."Integer Field", 'Record.Init() must reset non-PK fields to their defaults');
        // Verify Init does NOT remove from database — record 1 still exists
        Assert.IsTrue(Rec2.Get(1), 'Record.Init() must NOT remove record from database — it only resets the variable')
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
