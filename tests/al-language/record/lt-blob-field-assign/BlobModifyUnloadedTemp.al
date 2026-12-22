// Probe: a temporary row's Blob that was never loaded, at Modify and at a copy from a root XMLport element (AL Runner pull request 11079)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 73792, helper codeunit 73790, test codeunit 73791, xmlport 73790
// Rows are written through a second variable that shares the temporary table, so the variable that reads never holds the content. No cell
//   loads the Blob of a variable it writes from; the stored row is read afterwards through another sharing variable with CalcFields.
// Cells. "stored" is that reading: the Note, HasValue and the text.
//   C1 to C4: A holds T1 'hello-1' (Note 'a'), C is another temporary table with its own T1 'own' (Note 'c'). C1 A.Get, C := A, C.Modify,
//     C never read. C2 the same after C.Get. C3 C.Copy(A) without sharing, C.Modify. C4 the same after C.Get.
//   C5, C6: C shares A's table. A.Get, a third variable then writes 'changed' (Note 'w') to T1, C := A, C.Modify; in C6 C.Get runs before the
//     change.
//   P1 to P5: A reads T1, B writes 'changed' and Modifies, A sets Note 'p' and Modifies; A's view differs: P1 A.Get, SetRange(Note, '');
//     P2 SetRange(Note, 'x') before A.Get (the row is outside the filter); P3 A.Get, A.Reset; P4 A.Get, A.SetView of another view;
//     P5 A.Get, the key changed to T2 and back to T1.
//   P6 A.Get T1, A."No." := 'T2', A.Modify (under another row's key): what T1 and T2 hold.
//   X1 to X4: an export whose root element is a temporary table element with MinOccurs = Zero and MaxOccurs = Once, and OnPostXmlPort
//     copying the record: X1 two rows, C := Rec, a new key, Insert; X2 two rows, a new key on Rec itself, Insert; X3 and X4 the same
//     with one row. The shape of the root element follows XpRootTableOnceZeroRows.al.
//   D1, D2: a database row 'hello-1', read without CalcFields, assigned to a temporary table's own row 'own', Note changed, Modify; D2 after
//     C.Get. E1 to E4: a row T9 inserted or renamed from a record that never loaded the Blob, then modified; E4 with the Blob loaded.
//   "T9 before CalcFields" is HasValue of the row read through another variable, before any CalcFields. "T9 first" and "T9 first before
//   CalcFields" are the same two readings of E1 to E3 taken before the second Modify.
// MEASURED by an earlier CI run of corpus pull request 2465, the same on BC 27.5, 28.5 and 29.0: all 22 cells, without the "T9 first"
//   readings. No content travels from a variable that never loaded it, so a Modify leaves the stored Blob as it was, under its own key,
//   under another row's (P6) and from a database record (D1, D2); the Note is the writer's. A row inserted or renamed from such a
//   variable stays without content after another Modify (E1 to E3), answers HasValue Yes until CalcFields, and takes content once the
//   writer loaded it (E4). In X1 to X4 the inserted record holds no content; the record OnPostXmlPort sees is the second row with two
//   rows and the first with one.
// PREDICTED, not measured yet: the "T9 first" readings of E1 to E3.
// BC versions: 27, 28, 29 by CI

// local object: the rows, temporary everywhere except as the source of D1 and D2.
table 73792 "REC BlobModify Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Note; Text[30]) { }
        field(3; Body; Blob) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: seeding and reading through sharing variables.
codeunit 73790 "REC BlobModify Probe"
{
    // Writes the row through a second variable on the same temporary table: Rec never holds what was written.
    procedure Seed(var Rec: Record "REC BlobModify Row" temporary; Name: Code[20]; Note: Text; Content: Text)
    var
        Writer: Record "REC BlobModify Row" temporary;
        OutS: OutStream;
    begin
        Writer.Copy(Rec, true);
        Writer.Reset();
        Clear(Writer.Body);
        Writer.Init();
        Writer."No." := Name;
        Writer.Note := CopyStr(Note, 1, MaxStrLen(Writer.Note));
        Writer.Body.CreateOutStream(OutS);
        OutS.WriteText(Content);
        Writer.Insert();
    end;

    // Another variable on the same table writes a new content and Note to the row.
    procedure Change(var Rec: Record "REC BlobModify Row" temporary; Name: Code[20]; Note: Text; Content: Text)
    var
        Writer: Record "REC BlobModify Row" temporary;
        OutS: OutStream;
    begin
        Writer.Copy(Rec, true);
        Writer.Reset();
        Writer.Get(Name);
        Writer.Note := CopyStr(Note, 1, MaxStrLen(Writer.Note));
        Writer.Body.CreateOutStream(OutS);
        OutS.WriteText(Content);
        Writer.Modify();
    end;

    // The row as stored in Rec's table.
    procedure Stored(var Rec: Record "REC BlobModify Row" temporary; Name: Code[20]): Text
    var
        Reader: Record "REC BlobModify Row" temporary;
    begin
        Reader.Copy(Rec, true);
        Reader.Reset();
        if not Reader.Get(Name) then
            exit('no row');
        Reader.CalcFields(Body);
        exit(StrSubstNo('note=%1 %2', Reader.Note, Show(Reader)));
    end;

    // HasValue of the row read through another variable on Rec's table, before any CalcFields.
    procedure HasBeforeCalc(var Rec: Record "REC BlobModify Row" temporary; Name: Code[20]): Text
    var
        Reader: Record "REC BlobModify Row" temporary;
    begin
        Reader.Copy(Rec, true);
        Reader.Reset();
        if not Reader.Get(Name) then
            exit('no row');
        exit(Format(Reader.Body.HasValue()));
    end;

    procedure Show(var Rec: Record "REC BlobModify Row" temporary): Text
    var
        InS: InStream;
        Content: Text;
    begin
        if Rec.Body.HasValue() then begin
            Rec.Body.CreateInStream(InS);
            InS.ReadText(Content);
        end;
        exit(StrSubstNo('hasValue=%1 text=[%2]', Rec.Body.HasValue(), Content));
    end;
}

// local object: the root table element. Rows says how many rows are seeded, Mode the form OnPostXmlPort uses.
xmlport 73790 "REC BlobModify Export"
{
    Direction = Export;
    UseRequestPage = false;

    schema
    {
        tableelement(Item; "REC BlobModify Row")
        {
            UseTemporary = true;
            MinOccurs = Zero;
            MaxOccurs = Once;

            fieldelement(No; Item."No.") { }

            trigger OnPreXmlItem()
            var
                i: Integer;
            begin
                for i := 1 to Rows do
                    Probe.Seed(Item, 'T' + Format(i), 'a', 'hello-' + Format(i));
            end;
        }
    }

    trigger OnPostXmlPort()
    var
        C: Record "REC BlobModify Row" temporary;
    begin
        ReadKey := Item."No.";
        if Mode = 'copy' then begin
            C := Item;
            C."No." := CopyStr(Item."No." + 'A', 1, 20);
            C.Insert();
            C.CalcFields(Body);
            Copied := Probe.Show(C);
        end else begin
            Item."No." := CopyStr(Item."No." + 'A', 1, 20);
            Item.Insert();
            Item.CalcFields(Body);
            Copied := Probe.Show(Item);
        end;
    end;

    var
        Probe: Codeunit "REC BlobModify Probe";
        Mode: Text;
        ReadKey: Text;
        Copied: Text;
        Rows: Integer;

    procedure Setup(NewRows: Integer; NewMode: Text)
    begin
        Rows := NewRows;
        Mode := NewMode;
    end;

    procedure Result(var Key_: Text; var Content: Text)
    begin
        Key_ := ReadKey;
        Content := Copied;
    end;
}

codeunit 73791 "REC BlobModify Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Other_Assign_NeverRead_KeepsOwnContent()
    // CLAIM: (C1) C := A after A.Get, C.Modify, C never read: C's row keeps its own content and takes A's Note.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        A: Record "REC BlobModify Row" temporary;
        C: Record "REC BlobModify Row" temporary;
    begin
        Initialize();
        Probe.Seed(A, 'T1', 'a', 'hello-1');
        Probe.Seed(C, 'T1', 'c', 'own');
        A.Get('T1');
        C := A;
        C.Modify();
        Observer.Observe('stored', Probe.Stored(C, 'T1'));
        Observer.Expect('stored', 'note=a hasValue=Yes text=[own]');
        Observer.Verify();
    end;

    [Test]
    procedure Other_Assign_AfterGet_KeepsOwnContent()
    // CLAIM: (C2) As C1 after C.Get: the same.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        A: Record "REC BlobModify Row" temporary;
        C: Record "REC BlobModify Row" temporary;
    begin
        Initialize();
        Probe.Seed(A, 'T1', 'a', 'hello-1');
        Probe.Seed(C, 'T1', 'c', 'own');
        C.Get('T1');
        A.Get('T1');
        C := A;
        C.Modify();
        Observer.Observe('stored', Probe.Stored(C, 'T1'));
        Observer.Expect('stored', 'note=a hasValue=Yes text=[own]');
        Observer.Verify();
    end;

    [Test]
    procedure Other_Copy_NeverRead_KeepsOwnContent()
    // CLAIM: (C3) C.Copy(A) without sharing after A.Get, C.Modify: C's row keeps its own content.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        A: Record "REC BlobModify Row" temporary;
        C: Record "REC BlobModify Row" temporary;
    begin
        Initialize();
        Probe.Seed(A, 'T1', 'a', 'hello-1');
        Probe.Seed(C, 'T1', 'c', 'own');
        A.Get('T1');
        C.Copy(A);
        C.Modify();
        Observer.Observe('stored', Probe.Stored(C, 'T1'));
        Observer.Expect('stored', 'note=a hasValue=Yes text=[own]');
        Observer.Verify();
    end;

    [Test]
    procedure Other_Copy_AfterGet_KeepsOwnContent()
    // CLAIM: (C4) As C3 after C.Get: the same.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        A: Record "REC BlobModify Row" temporary;
        C: Record "REC BlobModify Row" temporary;
    begin
        Initialize();
        Probe.Seed(A, 'T1', 'a', 'hello-1');
        Probe.Seed(C, 'T1', 'c', 'own');
        C.Get('T1');
        A.Get('T1');
        C.Copy(A);
        C.Modify();
        Observer.Observe('stored', Probe.Stored(C, 'T1'));
        Observer.Expect('stored', 'note=a hasValue=Yes text=[own]');
        Observer.Verify();
    end;

    [Test]
    procedure Shared_Assign_NeverRead_KeepsNewerContent()
    // CLAIM: (C5) On a shared table, the row changed after A.Get: C := A and C.Modify leave the newer content and write A's Note.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        A: Record "REC BlobModify Row" temporary;
        C: Record "REC BlobModify Row" temporary;
    begin
        Initialize();
        Probe.Seed(A, 'T1', 'a', 'hello-1');
        C.Copy(A, true);
        A.Get('T1');
        Probe.Change(A, 'T1', 'w', 'changed');
        C := A;
        C.Modify();
        Observer.Observe('stored', Probe.Stored(A, 'T1'));
        Observer.Expect('stored', 'note=a hasValue=Yes text=[changed]');
        Observer.Verify();
    end;

    [Test]
    procedure Shared_Assign_AfterGet_KeepsNewerContent()
    // CLAIM: (C6) As C5 with C.Get before the change: the same.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        A: Record "REC BlobModify Row" temporary;
        C: Record "REC BlobModify Row" temporary;
    begin
        Initialize();
        Probe.Seed(A, 'T1', 'a', 'hello-1');
        C.Copy(A, true);
        C.Get('T1');
        A.Get('T1');
        Probe.Change(A, 'T1', 'w', 'changed');
        C := A;
        C.Modify();
        Observer.Observe('stored', Probe.Stored(A, 'T1'));
        Observer.Expect('stored', 'note=a hasValue=Yes text=[changed]');
        Observer.Verify();
    end;

    [Test]
    procedure Stale_FilterAfterGet_KeepsNewerContent()
    // CLAIM: (P1) A stale Modify after a SetRange set behind the Get leaves the newer content.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        A: Record "REC BlobModify Row" temporary;
    begin
        Initialize();
        Probe.Seed(A, 'T1', '', 'hello-1');
        A.Get('T1');
        Probe.Change(A, 'T1', 'w', 'changed');
        A.SetRange(Note, '');
        A.Note := 'p';
        A.Modify();
        Observer.Observe('stored', Probe.Stored(A, 'T1'));
        Observer.Expect('stored', 'note=p hasValue=Yes text=[changed]');
        Observer.Verify();
    end;

    [Test]
    procedure Stale_RowOutsideFilter_KeepsNewerContent()
    // CLAIM: (P2) A stale Modify of a row that A.Get read outside A's filter leaves the newer content.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        A: Record "REC BlobModify Row" temporary;
    begin
        Initialize();
        Probe.Seed(A, 'T1', '', 'hello-1');
        A.SetRange(Note, 'x');
        A.Get('T1');
        Probe.Change(A, 'T1', 'w', 'changed');
        A.Note := 'p';
        A.Modify();
        Observer.Observe('stored', Probe.Stored(A, 'T1'));
        Observer.Expect('stored', 'note=p hasValue=Yes text=[changed]');
        Observer.Verify();
    end;

    [Test]
    procedure Stale_Reset_KeepsNewerContent()
    // CLAIM: (P3) A stale Modify after A.Reset leaves the newer content.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        A: Record "REC BlobModify Row" temporary;
    begin
        Initialize();
        Probe.Seed(A, 'T1', '', 'hello-1');
        A.Get('T1');
        Probe.Change(A, 'T1', 'w', 'changed');
        A.Reset();
        A.Note := 'p';
        A.Modify();
        Observer.Observe('stored', Probe.Stored(A, 'T1'));
        Observer.Expect('stored', 'note=p hasValue=Yes text=[changed]');
        Observer.Verify();
    end;

    [Test]
    procedure Stale_SetView_KeepsNewerContent()
    // CLAIM: (P4) A stale Modify after A.SetView of another view leaves the newer content.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        A: Record "REC BlobModify Row" temporary;
    begin
        Initialize();
        Probe.Seed(A, 'T1', '', 'hello-1');
        A.Get('T1');
        Probe.Change(A, 'T1', 'w', 'changed');
        A.SetView('WHERE(Note=FILTER(z))');
        A.Note := 'p';
        A.Modify();
        Observer.Observe('stored', Probe.Stored(A, 'T1'));
        Observer.Expect('stored', 'note=p hasValue=Yes text=[changed]');
        Observer.Verify();
    end;

    [Test]
    procedure Stale_KeyChangedAndBack_KeepsNewerContent()
    // CLAIM: (P5) A stale Modify after the key was changed and set back leaves the newer content.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        A: Record "REC BlobModify Row" temporary;
    begin
        Initialize();
        Probe.Seed(A, 'T1', '', 'hello-1');
        A.Get('T1');
        Probe.Change(A, 'T1', 'w', 'changed');
        A."No." := 'T2';
        A."No." := 'T1';
        A.Note := 'p';
        A.Modify();
        Observer.Observe('stored', Probe.Stored(A, 'T1'));
        Observer.Expect('stored', 'note=p hasValue=Yes text=[changed]');
        Observer.Verify();
    end;

    [Test]
    procedure Stale_OtherRowsKey_KeepsTargetContent()
    // CLAIM: (P6) A.Get of T1, the key set to T2, Modify: T2 keeps its content and takes the Note; T1 is as before.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        A: Record "REC BlobModify Row" temporary;
    begin
        Initialize();
        Probe.Seed(A, 'T1', '', 'hello-1');
        Probe.Seed(A, 'T2', '', 'hello-2');
        A.Get('T1');
        A."No." := 'T2';
        A.Note := 'p';
        A.Modify();
        Observer.Observe('T2', Probe.Stored(A, 'T2'));
        Observer.Observe('T1', Probe.Stored(A, 'T1'));
        Observer.Expect('T2', 'note=p hasValue=Yes text=[hello-2]');
        Observer.Expect('T1', 'note= hasValue=Yes text=[hello-1]');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPortRoot_TwoRows_Copy_NoContent()
    // CLAIM: (X1) OnPostXmlPort of an export with a temporary root element over 2 row(s): C := Rec with a new key and Insert; the inserted
    //   record holds no content.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        Export: XmlPort "REC BlobModify Export";
        Sink: Record "REC BlobModify Row" temporary;
        OutS: OutStream;
        ReadKey: Text;
        Content: Text;
    begin
        Initialize();
        Sink.Body.CreateOutStream(OutS);
        Export.Setup(2, 'copy');
        Export.SetDestination(OutS);
        Export.Export();
        Export.Result(ReadKey, Content);
        Observer.Observe('read', ReadKey);
        Observer.Observe('copy', Content);
        Observer.Expect('read', 'T2');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPortRoot_TwoRows_Rekey_NoContent()
    // CLAIM: (X2) OnPostXmlPort of an export with a temporary root element over 2 row(s): a new key on Rec and Insert; the inserted record
    //   holds no content.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        Export: XmlPort "REC BlobModify Export";
        Sink: Record "REC BlobModify Row" temporary;
        OutS: OutStream;
        ReadKey: Text;
        Content: Text;
    begin
        Initialize();
        Sink.Body.CreateOutStream(OutS);
        Export.Setup(2, 'rekey');
        Export.SetDestination(OutS);
        Export.Export();
        Export.Result(ReadKey, Content);
        Observer.Observe('read', ReadKey);
        Observer.Observe('copy', Content);
        Observer.Expect('read', 'T2');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPortRoot_OneRows_Copy_NoContent()
    // CLAIM: (X3) OnPostXmlPort of an export with a temporary root element over 1 row(s): C := Rec with a new key and Insert; the inserted
    //   record holds no content.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        Export: XmlPort "REC BlobModify Export";
        Sink: Record "REC BlobModify Row" temporary;
        OutS: OutStream;
        ReadKey: Text;
        Content: Text;
    begin
        Initialize();
        Sink.Body.CreateOutStream(OutS);
        Export.Setup(1, 'copy');
        Export.SetDestination(OutS);
        Export.Export();
        Export.Result(ReadKey, Content);
        Observer.Observe('read', ReadKey);
        Observer.Observe('copy', Content);
        Observer.Expect('read', 'T1');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPortRoot_OneRows_Rekey_NoContent()
    // CLAIM: (X4) OnPostXmlPort of an export with a temporary root element over 1 row(s): a new key on Rec and Insert; the inserted record
    //   holds no content.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        Export: XmlPort "REC BlobModify Export";
        Sink: Record "REC BlobModify Row" temporary;
        OutS: OutStream;
        ReadKey: Text;
        Content: Text;
    begin
        Initialize();
        Sink.Body.CreateOutStream(OutS);
        Export.Setup(1, 'rekey');
        Export.SetDestination(OutS);
        Export.Export();
        Export.Result(ReadKey, Content);
        Observer.Observe('read', ReadKey);
        Observer.Observe('copy', Content);
        Observer.Expect('read', 'T1');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Database_Assign_NeverRead_KeepsOwnContent()
    // CLAIM: (D1) C := D from a database record read without CalcFields, onto a temporary table's own row, Note changed, C.Modify: C's row
    //   keeps its own content.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        Source: Record "REC BlobModify Row";
        D: Record "REC BlobModify Row";
        C: Record "REC BlobModify Row" temporary;
        OutS: OutStream;
    begin
        Initialize();
        Source."No." := 'T1';
        Source.Note := 'd';
        Source.Body.CreateOutStream(OutS);
        OutS.WriteText('hello-1');
        Source.Insert();
        Probe.Seed(C, 'T1', 'c', 'own');
        D.Get('T1');
        C := D;
        C.Note := 'n';
        C.Modify();
        Observer.Observe('stored', Probe.Stored(C, 'T1'));
        Observer.Observe('has before CalcFields', Probe.HasBeforeCalc(C, 'T1'));
        Observer.Expect('stored', 'note=n hasValue=Yes text=[own]');
        Observer.Expect('has before CalcFields', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Database_Assign_AfterGet_KeepsOwnContent()
    // CLAIM: (D2) As D1 after C.Get: the same.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        Source: Record "REC BlobModify Row";
        D: Record "REC BlobModify Row";
        C: Record "REC BlobModify Row" temporary;
        OutS: OutStream;
    begin
        Initialize();
        Source."No." := 'T1';
        Source.Note := 'd';
        Source.Body.CreateOutStream(OutS);
        OutS.WriteText('hello-1');
        Source.Insert();
        Probe.Seed(C, 'T1', 'c', 'own');
        C.Get('T1');
        D.Get('T1');
        C := D;
        C.Note := 'n';
        C.Modify();
        Observer.Observe('stored', Probe.Stored(C, 'T1'));
        Observer.Observe('has before CalcFields', Probe.HasBeforeCalc(C, 'T1'));
        Observer.Expect('stored', 'note=n hasValue=Yes text=[own]');
        Observer.Expect('has before CalcFields', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure LeftEmpty_Insert_OtherModify_StaysEmpty()
    // CLAIM: (E1) A row inserted from a record that never loaded the Blob, then Modify of it by another variable holding T1's unloaded
    //   content under its key: the row is without content before that Modify and stays so.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        A: Record "REC BlobModify Row" temporary;
        B: Record "REC BlobModify Row" temporary;
    begin
        Initialize();
        Probe.Seed(A, 'T1', '', 'hello-1');
        B.Copy(A, true);
        A.Get('T1');
        A."No." := 'T9';
        A.Insert();
        Observer.Observe('T9 first before CalcFields', Probe.HasBeforeCalc(A, 'T9'));
        Observer.Observe('T9 first', Probe.Stored(A, 'T9'));
        B.Get('T1');
        B."No." := 'T9';
        B.Note := 'b';
        B.Modify();
        Observer.Observe('T9', Probe.Stored(A, 'T9'));
        Observer.Observe('T9 before CalcFields', Probe.HasBeforeCalc(A, 'T9'));
        Observer.Expect('T9', 'note=b hasValue=No text=[]');
        Observer.Expect('T9 before CalcFields', 'Yes');
        Observer.Expect('T9 first before CalcFields', 'Yes');
        Observer.Expect('T9 first', 'note= hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure LeftEmpty_Insert_SameModify_StaysEmpty()
    // CLAIM: (E2) The same with A itself changing Note and doing Modify after its Insert: without content before and after that Modify.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        A: Record "REC BlobModify Row" temporary;
        B: Record "REC BlobModify Row" temporary;
    begin
        Initialize();
        Probe.Seed(A, 'T1', '', 'hello-1');
        B.Copy(A, true);
        A.Get('T1');
        A."No." := 'T9';
        A.Insert();
        Observer.Observe('T9 first before CalcFields', Probe.HasBeforeCalc(A, 'T9'));
        Observer.Observe('T9 first', Probe.Stored(A, 'T9'));
        A.Note := 'a';
        A.Modify();
        Observer.Observe('T9', Probe.Stored(A, 'T9'));
        Observer.Observe('T9 before CalcFields', Probe.HasBeforeCalc(A, 'T9'));
        Observer.Expect('T9', 'note=a hasValue=No text=[]');
        Observer.Expect('T9 before CalcFields', 'Yes');
        Observer.Expect('T9 first before CalcFields', 'Yes');
        Observer.Expect('T9 first', 'note= hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure LeftEmpty_Rename_OtherModify_StaysEmpty()
    // CLAIM: (E3) T1 renamed to T9 by a record that never loaded the Blob, then Modify by another variable holding T2's unloaded content
    //   under key T9: T9 is without content before that Modify and after it.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        A: Record "REC BlobModify Row" temporary;
        B: Record "REC BlobModify Row" temporary;
    begin
        Initialize();
        Probe.Seed(A, 'T1', '', 'hello-1');
        Probe.Seed(A, 'T2', '', 'hello-2');
        B.Copy(A, true);
        A.Get('T1');
        A.Rename('T9');
        Observer.Observe('T9 first before CalcFields', Probe.HasBeforeCalc(A, 'T9'));
        Observer.Observe('T9 first', Probe.Stored(A, 'T9'));
        B.Get('T2');
        B."No." := 'T9';
        B.Note := 'b';
        B.Modify();
        Observer.Observe('T9', Probe.Stored(A, 'T9'));
        Observer.Observe('T9 before CalcFields', Probe.HasBeforeCalc(A, 'T9'));
        Observer.Expect('T9', 'note=b hasValue=No text=[]');
        Observer.Expect('T9 before CalcFields', 'Yes');
        Observer.Expect('T9 first before CalcFields', 'Yes');
        Observer.Expect('T9 first', 'note= hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_Control_StoresContent()
    // CLAIM: (E4) The control of E1 with B.CalcFields(Body) before the key change: the Modify stores T1's content in T9.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "REC BlobModify Probe";
        A: Record "REC BlobModify Row" temporary;
        B: Record "REC BlobModify Row" temporary;
    begin
        Initialize();
        Probe.Seed(A, 'T1', '', 'hello-1');
        B.Copy(A, true);
        A.Get('T1');
        A."No." := 'T9';
        A.Insert();
        B.Get('T1');
        B.CalcFields(Body);
        B."No." := 'T9';
        B.Note := 'b';
        B.Modify();
        Observer.Observe('T9', Probe.Stored(A, 'T9'));
        Observer.Observe('T9 before CalcFields', Probe.HasBeforeCalc(A, 'T9'));
        Observer.Expect('T9', 'note=b hasValue=Yes text=[hello-1]');
        Observer.Expect('T9 before CalcFields', 'Yes');
        Observer.Verify();
    end;

    // Every test starts here: no last error and no row in the database. The other rows are temporary.
    local procedure Initialize()
    var
        Stored: Record "REC BlobModify Row";
    begin
        Stored.DeleteAll();
        ClearLastError();
    end;
}
