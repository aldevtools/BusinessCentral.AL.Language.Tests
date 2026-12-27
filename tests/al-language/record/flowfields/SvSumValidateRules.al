// Scope: in-scope. Fixtures used: Probe Observer (codeunit 69160).
// Probe (an outside suite, issue 6924): Validate on a Decimal Sum FlowField: when it writes a source row, which values the row
// gets from the CalcFormula conditions, which source keys it accepts, the errors, and a temporary parent.
// BC versions: 27, 28, 29
// local object: the source tables' key types, InitValues, triggers and the FlowFields' CalcFormulas are what is measured

table 87600 "SV Code" { DataClassification = SystemMetadata; fields { field(1; K1; Code[10]) { } field(2; "Parent No."; Integer) { } field(3; Amount; Decimal) { } } keys { key(PK; K1) { } } }

table 87601 "SV Two" { DataClassification = SystemMetadata; fields { field(1; K1; Integer) { } field(5; K2; Integer) { } field(2; "Parent No."; Integer) { } field(3; Amount; Decimal) { } } keys { key(PK; K1, K2) { } } }

table 87602 "SV IntBool" { DataClassification = SystemMetadata; fields { field(1; K1; Integer) { } field(5; K2; Boolean) { } field(2; "Parent No."; Integer) { } field(3; Amount; Decimal) { } } keys { key(PK; K1, K2) { } } }

table 87603 "SV Guid" { DataClassification = SystemMetadata; fields { field(1; K1; Guid) { } field(2; "Parent No."; Integer) { } field(3; Amount; Decimal) { } } keys { key(PK; K1) { } } }

table 87604 "SV Opt" { DataClassification = SystemMetadata; fields { field(1; K1; Option) { OptionMembers = A,B,C,D,E; } field(2; "Parent No."; Integer) { } field(3; Amount; Decimal) { } } keys { key(PK; K1) { } } }

table 87605 "SVO Log" { DataClassification = SystemMetadata; fields { field(1; "Entry No."; Integer) { AutoIncrement = true; } field(2; Msg; Text[250]) { } } keys { key(PK; "Entry No.") { } } }

table 87606 "SV Full"
{ DataClassification = SystemMetadata;
  fields {
    field(1; "Entry No."; Integer) { trigger OnValidate() begin Log('val Entry'); end; }
    field(2; "Parent No."; Integer) { trigger OnValidate() begin Log('val Parent'); end; }
    field(3; Amount; Decimal) { trigger OnValidate() begin Log('val Amount'); end; }
    field(4; Kind; Code[10]) { trigger OnValidate() begin Log('val Kind'); end; }
    field(5; Note; Text[30]) { InitValue = 'init'; }
    field(6; Flag; Boolean) { InitValue = true; }
    field(7; Num; Integer) { InitValue = 42; }
    field(8; Opt; Option) { OptionMembers = A,B,C; InitValue = C; }
    field(9; Dec; Decimal) { InitValue = 1.5; }
    field(10; "Post Date"; Date) { }
    field(11; SetInTrigger; Text[30]) { }
  }
  keys { key(PK; "Entry No.") { } }
  trigger OnInsert() begin Log('OnInsert e=' + Format("Entry No.") + ' x=' + Format(xRec."Entry No.") + ' a=' + Format(Amount, 0, 9)); SetInTrigger := 'trig'; end;
  local procedure Log(T: Text) var L: Record "SVO Log"; begin L.Msg := T; L.Insert(); end;
}

table 87607 "SV Auto" { DataClassification = SystemMetadata; fields { field(1; "Entry No."; Integer) { AutoIncrement = true; } field(2; "Parent No."; Integer) { } field(3; Amount; Decimal) { } } keys { key(PK; "Entry No.") { } } }

table 87613 "SVO Parent" { DataClassification = SystemMetadata; fields { field(1; "No."; Integer) { } field(10; FCode; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Code".Amount where("Parent No." = field("No."))); } field(11; NCode; Decimal) { FieldClass = FlowField; CalcFormula = - sum("SV Code".Amount where("Parent No." = field("No."))); } field(12; FTwo; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Two".Amount where("Parent No." = field("No."))); } field(13; NTwo; Decimal) { FieldClass = FlowField; CalcFormula = - sum("SV Two".Amount where("Parent No." = field("No."))); } field(14; FIntBool; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV IntBool".Amount where("Parent No." = field("No."))); } field(15; NIntBool; Decimal) { FieldClass = FlowField; CalcFormula = - sum("SV IntBool".Amount where("Parent No." = field("No."))); } field(16; FGuid; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Guid".Amount where("Parent No." = field("No."))); } field(17; NGuid; Decimal) { FieldClass = FlowField; CalcFormula = - sum("SV Guid".Amount where("Parent No." = field("No."))); } field(18; FOpt; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Opt".Amount where("Parent No." = field("No."))); } field(19; NOpt; Decimal) { FieldClass = FlowField; CalcFormula = - sum("SV Opt".Amount where("Parent No." = field("No."))); } field(40; Full; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."))); } field(41; NegFull; Decimal) { FieldClass = FlowField; CalcFormula = - sum("SV Full".Amount where("Parent No." = field("No."))); } field(42; FConstK; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = const('K'))); } field(43; FFiltOne; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter('A'))); } field(44; FFiltOr; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter('A|B'))); } field(45; FFiltNe; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter(<>'X'))); } field(46; FFiltRng; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter('B'..'D'))); } field(47; FBool; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Flag = const(false))); } field(51; FFiltNotBlank; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter(<>''))); } field(52; FFiltUp; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter('..C'))); } field(53; FFiltDown; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter('B..'))); } field(54; FFiltWild; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter('A*'))); } field(55; FFiltCase; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter('@a'))); } field(48; FFiltBlank; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter(''))); } field(50; FAuto; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Auto".Amount where("Parent No." = field("No."))); } field(56; FFlow; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = field("Kind Filter"))); } field(57; FCodeOr; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Code".Amount where("Parent No." = field("No."), K1 = filter('A|B'))); } field(58; FCodeConst; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Code".Amount where("Parent No." = field("No."), K1 = const('A'))); } field(59; "Kind Filter"; Code[10]) { FieldClass = FlowFilter; } } keys { key(PK; "No.") { } } }

codeunit 87601 "SVO Code"
{
  Subtype = Test;
  TestPermissions = Disabled;

  var
    Observer: Codeunit "Probe Observer";

  local procedure Init(var P: Record "SVO Parent")
  var S: Record "SV Code";
  begin Clear(Observer); S.DeleteAll(); P.DeleteAll(); P.Init(); P."No." := 1; P.Insert(); end;
  local procedure Add(N: Integer; A: Decimal)
  var S: Record "SV Code";
  begin S.Init(); S.K1 := 'R' + Format(N); S."Parent No." := 1; S.Amount := A; S.Insert(); end;
  local procedure Rows() T: Text
  var S: Record "SV Code";
  begin T := 'n=' + Format(S.Count()); if S.FindSet() then repeat T += ';' + Format(S."Parent No.") + '|' + Format(S.Amount, 0, 9); until S.Next() = 0; end;

  // CLAIM: a Validate that leaves the sum unchanged writes no row and does not check the source key.
  [Test]
  procedure UnchangedZeroSumWithoutRowsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P);
    P.Validate(FCode, 0);
    Observer.Observe('r', 'ok v=' + Format(P.FCode, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=0 rows=n=0');
    Observer.Verify();
  end;

  // CLAIM: a Code, two-Integer, Integer+Boolean, Guid or Option source key gives FlowFieldValidation when a row is needed.
  [Test]
  procedure NewSumWithoutRowsRefusesTheSourceKey()
  var P: Record "SVO Parent";
  begin
    Init(P);
    asserterror begin P.Validate(FCode, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Code table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure UnchangedSumWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    P.Validate(FCode, 10);
    Observer.Observe('r', 'ok v=' + Format(P.FCode, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=10 rows=n=2;1|5;1|5');
    Observer.Verify();
  end;

  [Test]
  procedure ChangeToZeroRefusesTheSourceKey()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    asserterror begin P.Validate(FCode, 0); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Code table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure UnchangedZeroSumWithRowsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, -5);
    P.Validate(FCode, 0);
    Observer.Observe('r', 'ok v=' + Format(P.FCode, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=0 rows=n=2;1|5;1|-5');
    Observer.Verify();
  end;

  [Test]
  procedure OneArgumentWithoutRowsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P);
    P.Validate(FCode);
    Observer.Observe('r', 'ok v=' + Format(P.FCode, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=0 rows=n=0');
    Observer.Verify();
  end;

  [Test]
  procedure OneArgumentAfterCalcFieldsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    P.CalcFields(FCode); P.Validate(FCode);
    Observer.Observe('r', 'ok v=' + Format(P.FCode, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=10 rows=n=2;1|5;1|5');
    Observer.Verify();
  end;

  [Test]
  procedure OneArgumentWithoutCalcFieldsRefusesTheSourceKey()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    asserterror begin P.Validate(FCode); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Code table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure NegatedZeroSumWithoutRowsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P);
    P.Validate(NCode, 0);
    Observer.Observe('r', 'ok v=' + Format(P.NCode, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=0 rows=n=0');
    Observer.Verify();
  end;

  [Test]
  procedure NegatedUnchangedSumWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    P.Validate(NCode, -10);
    Observer.Observe('r', 'ok v=' + Format(P.NCode, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=-10 rows=n=2;1|5;1|5');
    Observer.Verify();
  end;

  [Test]
  procedure NegatedNewSumRefusesTheSourceKey()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    asserterror begin P.Validate(NCode, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Code table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure TemporaryParentUnchangedSumWritesNoRow()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 5); Add(2, 5);
    T := P; T.Insert(); T.Validate(FCode, 10); P.FCode := T.FCode;
    Observer.Observe('r', 'ok v=' + Format(P.FCode, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=10 rows=n=2;1|5;1|5');
    Observer.Verify();
  end;

  [Test]
  procedure TemporaryParentNewSumRefusesTheSourceKey()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 5); Add(2, 5);
    asserterror begin T := P; T.Insert(); T.Validate(FCode, 7); P.FCode := T.FCode; end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Code table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;
}

codeunit 87604 "SVO Two"
{
  Subtype = Test;
  TestPermissions = Disabled;

  var
    Observer: Codeunit "Probe Observer";

  local procedure Init(var P: Record "SVO Parent")
  var S: Record "SV Two";
  begin Clear(Observer); S.DeleteAll(); P.DeleteAll(); P.Init(); P."No." := 1; P.Insert(); end;
  local procedure Add(N: Integer; A: Decimal)
  var S: Record "SV Two";
  begin S.Init(); S.K1 := N; S."Parent No." := 1; S.Amount := A; S.Insert(); end;
  local procedure Rows() T: Text
  var S: Record "SV Two";
  begin T := 'n=' + Format(S.Count()); if S.FindSet() then repeat T += ';' + Format(S."Parent No.") + '|' + Format(S.Amount, 0, 9); until S.Next() = 0; end;

  [Test]
  procedure UnchangedZeroSumWithoutRowsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P);
    P.Validate(FTwo, 0);
    Observer.Observe('r', 'ok v=' + Format(P.FTwo, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=0 rows=n=0');
    Observer.Verify();
  end;

  [Test]
  procedure NewSumWithoutRowsRefusesTheSourceKey()
  var P: Record "SVO Parent";
  begin
    Init(P);
    asserterror begin P.Validate(FTwo, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Two table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure UnchangedSumWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    P.Validate(FTwo, 10);
    Observer.Observe('r', 'ok v=' + Format(P.FTwo, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=10 rows=n=2;1|5;1|5');
    Observer.Verify();
  end;

  [Test]
  procedure ChangeToZeroRefusesTheSourceKey()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    asserterror begin P.Validate(FTwo, 0); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Two table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure UnchangedZeroSumWithRowsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, -5);
    P.Validate(FTwo, 0);
    Observer.Observe('r', 'ok v=' + Format(P.FTwo, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=0 rows=n=2;1|5;1|-5');
    Observer.Verify();
  end;

  [Test]
  procedure OneArgumentWithoutRowsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P);
    P.Validate(FTwo);
    Observer.Observe('r', 'ok v=' + Format(P.FTwo, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=0 rows=n=0');
    Observer.Verify();
  end;

  [Test]
  procedure OneArgumentAfterCalcFieldsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    P.CalcFields(FTwo); P.Validate(FTwo);
    Observer.Observe('r', 'ok v=' + Format(P.FTwo, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=10 rows=n=2;1|5;1|5');
    Observer.Verify();
  end;

  [Test]
  procedure OneArgumentWithoutCalcFieldsRefusesTheSourceKey()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    asserterror begin P.Validate(FTwo); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Two table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure NegatedZeroSumWithoutRowsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P);
    P.Validate(NTwo, 0);
    Observer.Observe('r', 'ok v=' + Format(P.NTwo, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=0 rows=n=0');
    Observer.Verify();
  end;

  [Test]
  procedure NegatedUnchangedSumWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    P.Validate(NTwo, -10);
    Observer.Observe('r', 'ok v=' + Format(P.NTwo, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=-10 rows=n=2;1|5;1|5');
    Observer.Verify();
  end;

  [Test]
  procedure NegatedNewSumRefusesTheSourceKey()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    asserterror begin P.Validate(NTwo, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Two table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure TemporaryParentUnchangedSumWritesNoRow()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 5); Add(2, 5);
    T := P; T.Insert(); T.Validate(FTwo, 10); P.FTwo := T.FTwo;
    Observer.Observe('r', 'ok v=' + Format(P.FTwo, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=10 rows=n=2;1|5;1|5');
    Observer.Verify();
  end;

  [Test]
  procedure TemporaryParentNewSumRefusesTheSourceKey()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 5); Add(2, 5);
    asserterror begin T := P; T.Insert(); T.Validate(FTwo, 7); P.FTwo := T.FTwo; end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Two table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;
}

codeunit 87606 "SVO IntBool"
{
  Subtype = Test;
  TestPermissions = Disabled;

  var
    Observer: Codeunit "Probe Observer";

  local procedure Init(var P: Record "SVO Parent")
  var S: Record "SV IntBool";
  begin Clear(Observer); S.DeleteAll(); P.DeleteAll(); P.Init(); P."No." := 1; P.Insert(); end;
  local procedure Add(N: Integer; A: Decimal)
  var S: Record "SV IntBool";
  begin S.Init(); S.K1 := N; S."Parent No." := 1; S.Amount := A; S.Insert(); end;
  local procedure Rows() T: Text
  var S: Record "SV IntBool";
  begin T := 'n=' + Format(S.Count()); if S.FindSet() then repeat T += ';' + Format(S."Parent No.") + '|' + Format(S.Amount, 0, 9); until S.Next() = 0; end;

  [Test]
  procedure UnchangedZeroSumWithoutRowsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P);
    P.Validate(FIntBool, 0);
    Observer.Observe('r', 'ok v=' + Format(P.FIntBool, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=0 rows=n=0');
    Observer.Verify();
  end;

  [Test]
  procedure NewSumWithoutRowsRefusesTheSourceKey()
  var P: Record "SVO Parent";
  begin
    Init(P);
    asserterror begin P.Validate(FIntBool, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV IntBool table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure UnchangedSumWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    P.Validate(FIntBool, 10);
    Observer.Observe('r', 'ok v=' + Format(P.FIntBool, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=10 rows=n=2;1|5;1|5');
    Observer.Verify();
  end;

  [Test]
  procedure ChangeToZeroRefusesTheSourceKey()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    asserterror begin P.Validate(FIntBool, 0); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV IntBool table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure UnchangedZeroSumWithRowsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, -5);
    P.Validate(FIntBool, 0);
    Observer.Observe('r', 'ok v=' + Format(P.FIntBool, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=0 rows=n=2;1|5;1|-5');
    Observer.Verify();
  end;

  [Test]
  procedure OneArgumentWithoutRowsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P);
    P.Validate(FIntBool);
    Observer.Observe('r', 'ok v=' + Format(P.FIntBool, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=0 rows=n=0');
    Observer.Verify();
  end;

  [Test]
  procedure OneArgumentAfterCalcFieldsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    P.CalcFields(FIntBool); P.Validate(FIntBool);
    Observer.Observe('r', 'ok v=' + Format(P.FIntBool, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=10 rows=n=2;1|5;1|5');
    Observer.Verify();
  end;

  [Test]
  procedure OneArgumentWithoutCalcFieldsRefusesTheSourceKey()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    asserterror begin P.Validate(FIntBool); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV IntBool table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure NegatedZeroSumWithoutRowsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P);
    P.Validate(NIntBool, 0);
    Observer.Observe('r', 'ok v=' + Format(P.NIntBool, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=0 rows=n=0');
    Observer.Verify();
  end;

  [Test]
  procedure NegatedUnchangedSumWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    P.Validate(NIntBool, -10);
    Observer.Observe('r', 'ok v=' + Format(P.NIntBool, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=-10 rows=n=2;1|5;1|5');
    Observer.Verify();
  end;

  [Test]
  procedure NegatedNewSumRefusesTheSourceKey()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    asserterror begin P.Validate(NIntBool, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV IntBool table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure TemporaryParentUnchangedSumWritesNoRow()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 5); Add(2, 5);
    T := P; T.Insert(); T.Validate(FIntBool, 10); P.FIntBool := T.FIntBool;
    Observer.Observe('r', 'ok v=' + Format(P.FIntBool, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=10 rows=n=2;1|5;1|5');
    Observer.Verify();
  end;

  [Test]
  procedure TemporaryParentNewSumRefusesTheSourceKey()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 5); Add(2, 5);
    asserterror begin T := P; T.Insert(); T.Validate(FIntBool, 7); P.FIntBool := T.FIntBool; end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV IntBool table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;
}

codeunit 87608 "SVO Guid"
{
  Subtype = Test;
  TestPermissions = Disabled;

  var
    Observer: Codeunit "Probe Observer";

  local procedure Init(var P: Record "SVO Parent")
  var S: Record "SV Guid";
  begin Clear(Observer); S.DeleteAll(); P.DeleteAll(); P.Init(); P."No." := 1; P.Insert(); end;
  local procedure Add(N: Integer; A: Decimal)
  var S: Record "SV Guid";
  begin S.Init(); Evaluate(S.K1, StrSubstNo('{00000000-0000-0000-0000-00000000000%1}', N)); S."Parent No." := 1; S.Amount := A; S.Insert(); end;
  local procedure Rows() T: Text
  var S: Record "SV Guid";
  begin T := 'n=' + Format(S.Count()); if S.FindSet() then repeat T += ';' + Format(S."Parent No.") + '|' + Format(S.Amount, 0, 9); until S.Next() = 0; end;

  [Test]
  procedure UnchangedZeroSumWithoutRowsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P);
    P.Validate(FGuid, 0);
    Observer.Observe('r', 'ok v=' + Format(P.FGuid, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=0 rows=n=0');
    Observer.Verify();
  end;

  [Test]
  procedure NewSumWithoutRowsRefusesTheSourceKey()
  var P: Record "SVO Parent";
  begin
    Init(P);
    asserterror begin P.Validate(FGuid, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Guid table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure UnchangedSumWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    P.Validate(FGuid, 10);
    Observer.Observe('r', 'ok v=' + Format(P.FGuid, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=10 rows=n=2;1|5;1|5');
    Observer.Verify();
  end;

  [Test]
  procedure ChangeToZeroRefusesTheSourceKey()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    asserterror begin P.Validate(FGuid, 0); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Guid table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure UnchangedZeroSumWithRowsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, -5);
    P.Validate(FGuid, 0);
    Observer.Observe('r', 'ok v=' + Format(P.FGuid, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=0 rows=n=2;1|5;1|-5');
    Observer.Verify();
  end;

  [Test]
  procedure OneArgumentWithoutRowsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P);
    P.Validate(FGuid);
    Observer.Observe('r', 'ok v=' + Format(P.FGuid, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=0 rows=n=0');
    Observer.Verify();
  end;

  [Test]
  procedure OneArgumentAfterCalcFieldsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    P.CalcFields(FGuid); P.Validate(FGuid);
    Observer.Observe('r', 'ok v=' + Format(P.FGuid, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=10 rows=n=2;1|5;1|5');
    Observer.Verify();
  end;

  [Test]
  procedure OneArgumentWithoutCalcFieldsRefusesTheSourceKey()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    asserterror begin P.Validate(FGuid); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Guid table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure NegatedZeroSumWithoutRowsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P);
    P.Validate(NGuid, 0);
    Observer.Observe('r', 'ok v=' + Format(P.NGuid, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=0 rows=n=0');
    Observer.Verify();
  end;

  [Test]
  procedure NegatedUnchangedSumWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    P.Validate(NGuid, -10);
    Observer.Observe('r', 'ok v=' + Format(P.NGuid, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=-10 rows=n=2;1|5;1|5');
    Observer.Verify();
  end;

  [Test]
  procedure NegatedNewSumRefusesTheSourceKey()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    asserterror begin P.Validate(NGuid, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Guid table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure TemporaryParentUnchangedSumWritesNoRow()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 5); Add(2, 5);
    T := P; T.Insert(); T.Validate(FGuid, 10); P.FGuid := T.FGuid;
    Observer.Observe('r', 'ok v=' + Format(P.FGuid, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=10 rows=n=2;1|5;1|5');
    Observer.Verify();
  end;

  [Test]
  procedure TemporaryParentNewSumRefusesTheSourceKey()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 5); Add(2, 5);
    asserterror begin T := P; T.Insert(); T.Validate(FGuid, 7); P.FGuid := T.FGuid; end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Guid table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;
}

codeunit 87609 "SVO Opt"
{
  Subtype = Test;
  TestPermissions = Disabled;

  var
    Observer: Codeunit "Probe Observer";

  local procedure Init(var P: Record "SVO Parent")
  var S: Record "SV Opt";
  begin Clear(Observer); S.DeleteAll(); P.DeleteAll(); P.Init(); P."No." := 1; P.Insert(); end;
  local procedure Add(N: Integer; A: Decimal)
  var S: Record "SV Opt";
  begin S.Init(); S.K1 := N; S."Parent No." := 1; S.Amount := A; S.Insert(); end;
  local procedure Rows() T: Text
  var S: Record "SV Opt";
  begin T := 'n=' + Format(S.Count()); if S.FindSet() then repeat T += ';' + Format(S."Parent No.") + '|' + Format(S.Amount, 0, 9); until S.Next() = 0; end;

  [Test]
  procedure UnchangedZeroSumWithoutRowsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P);
    P.Validate(FOpt, 0);
    Observer.Observe('r', 'ok v=' + Format(P.FOpt, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=0 rows=n=0');
    Observer.Verify();
  end;

  [Test]
  procedure NewSumWithoutRowsRefusesTheSourceKey()
  var P: Record "SVO Parent";
  begin
    Init(P);
    asserterror begin P.Validate(FOpt, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Opt table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure UnchangedSumWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    P.Validate(FOpt, 10);
    Observer.Observe('r', 'ok v=' + Format(P.FOpt, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=10 rows=n=2;1|5;1|5');
    Observer.Verify();
  end;

  [Test]
  procedure ChangeToZeroRefusesTheSourceKey()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    asserterror begin P.Validate(FOpt, 0); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Opt table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure UnchangedZeroSumWithRowsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, -5);
    P.Validate(FOpt, 0);
    Observer.Observe('r', 'ok v=' + Format(P.FOpt, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=0 rows=n=2;1|5;1|-5');
    Observer.Verify();
  end;

  [Test]
  procedure OneArgumentWithoutRowsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P);
    P.Validate(FOpt);
    Observer.Observe('r', 'ok v=' + Format(P.FOpt, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=0 rows=n=0');
    Observer.Verify();
  end;

  [Test]
  procedure OneArgumentAfterCalcFieldsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    P.CalcFields(FOpt); P.Validate(FOpt);
    Observer.Observe('r', 'ok v=' + Format(P.FOpt, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=10 rows=n=2;1|5;1|5');
    Observer.Verify();
  end;

  [Test]
  procedure OneArgumentWithoutCalcFieldsRefusesTheSourceKey()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    asserterror begin P.Validate(FOpt); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Opt table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure NegatedZeroSumWithoutRowsWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P);
    P.Validate(NOpt, 0);
    Observer.Observe('r', 'ok v=' + Format(P.NOpt, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=0 rows=n=0');
    Observer.Verify();
  end;

  [Test]
  procedure NegatedUnchangedSumWritesNoRow()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    P.Validate(NOpt, -10);
    Observer.Observe('r', 'ok v=' + Format(P.NOpt, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=-10 rows=n=2;1|5;1|5');
    Observer.Verify();
  end;

  [Test]
  procedure NegatedNewSumRefusesTheSourceKey()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 5); Add(2, 5);
    asserterror begin P.Validate(NOpt, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Opt table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure TemporaryParentUnchangedSumWritesNoRow()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 5); Add(2, 5);
    T := P; T.Insert(); T.Validate(FOpt, 10); P.FOpt := T.FOpt;
    Observer.Observe('r', 'ok v=' + Format(P.FOpt, 0, 9) + ' rows=' + Rows());
    Observer.Expect('r', 'ok v=10 rows=n=2;1|5;1|5');
    Observer.Verify();
  end;

  [Test]
  procedure TemporaryParentNewSumRefusesTheSourceKey()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 5); Add(2, 5);
    asserterror begin T := P; T.Insert(); T.Validate(FOpt, 7); P.FOpt := T.FOpt; end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Opt table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;
}

codeunit 87610 "SVO Full"
{
  Subtype = Test;
  TestPermissions = Disabled;

  var
    Observer: Codeunit "Probe Observer";

  local procedure Init(var P: Record "SVO Parent")
  var S: Record "SV Full"; L: Record "SVO Log"; A: Record "SV Auto";
  begin Clear(Observer); S.DeleteAll(); A.DeleteAll(); P.DeleteAll(); P.Init(); P."No." := 1; P.Insert(); L.DeleteAll(); end;
  local procedure Add(N: Integer; K: Code[10]; A: Decimal)
  var S: Record "SV Full"; L: Record "SVO Log";
  begin S.Init(); S."Entry No." := N; S."Parent No." := 1; S.Kind := K; S.Amount := A; S.Insert(); L.DeleteAll(); end;
  local procedure Rows() T: Text
  var S: Record "SV Full"; L: Record "SVO Log";
  begin T := 'n=' + Format(S.Count()); if S.FindSet() then repeat
      T += ';' + Format(S."Entry No.") + '|' + Format(S."Parent No.") + '|' + Format(S.Amount, 0, 9) + '|k=' + S.Kind + '|' + S.Note + '|' + Format(S.Flag, 0, 9) + '|' + Format(S.Num) + '|' + Format(S.Opt) + '|' + Format(S.Dec, 0, 9) + '|d=' + Format(S."Post Date", 0, 9) + '|' + S.SetInTrigger;
    until S.Next() = 0;
    T += ' log:'; if L.FindSet() then repeat T += L.Msg + ';'; until L.Next() = 0;
  end;

  // CLAIM: the written row has its InitValues, its fields are validated in field number order, the sum field last, then OnInsert runs.
  [Test]
  procedure FullNoRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    P.Validate(Full, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.Full, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=1;1|1|7|k=|init|true|42|C|1.5|d=|trig log:val Parent;val Amount;OnInsert e=1 x=1 a=7;');
    Observer.Verify();
  end;

  [Test]
  procedure FullRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'A', 5); Add(2, 'B', 5);
    P.Validate(Full, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.Full, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=3;1|1|5|k=A|init|true|42|C|1.5|d=|;2|1|5|k=B|init|true|42|C|1.5|d=|;3|1|-3|k=|init|true|42|C|1.5|d=|trig log:val Parent;val Amount;OnInsert e=3 x=3 a=-3;');
    Observer.Verify();
  end;

  [Test]
  procedure OneArgAssigned()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    P.Full := 3; P.Validate(Full);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.Full, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=3 rows=n=1;1|1|3|k=|init|true|42|C|1.5|d=|trig log:val Parent;val Amount;OnInsert e=1 x=1 a=3;');
    Observer.Verify();
  end;

  [Test]
  procedure NegBothNonZero()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'A', 5); Add(2, 'B', 5);
    P.Validate(NegFull, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.NegFull, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=3;1|1|5|k=A|init|true|42|C|1.5|d=|;2|1|5|k=B|init|true|42|C|1.5|d=|;3|1|-17|k=|init|true|42|C|1.5|d=|trig log:val Parent;val Amount;OnInsert e=3 x=3 a=-17;');
    Observer.Verify();
  end;

  [Test]
  procedure NegBothNonZeroNeg()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'A', 5); Add(2, 'B', 5);
    P.Validate(NegFull, -7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.NegFull, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=-7 rows=n=3;1|1|5|k=A|init|true|42|C|1.5|d=|;2|1|5|k=B|init|true|42|C|1.5|d=|;3|1|-3|k=|init|true|42|C|1.5|d=|trig log:val Parent;val Amount;OnInsert e=3 x=3 a=-3;');
    Observer.Verify();
  end;

  [Test]
  procedure NegAssigned()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'A', 5); Add(2, 'B', 5);
    P.NegFull := -12; P.Validate(NegFull);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.NegFull, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=-12 rows=n=3;1|1|5|k=A|init|true|42|C|1.5|d=|;2|1|5|k=B|init|true|42|C|1.5|d=|;3|1|2|k=|init|true|42|C|1.5|d=|trig log:val Parent;val Amount;OnInsert e=3 x=3 a=2;');
    Observer.Verify();
  end;

  // CLAIM: a const condition writes its constant into the row.
  [Test]
  procedure FConstKNoRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    P.Validate(FConstK, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FConstK, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=1;1|1|7|k=K|init|true|42|C|1.5|d=|trig log:val Parent;val Kind;val Amount;OnInsert e=1 x=1 a=7;');
    Observer.Verify();
  end;

  [Test]
  procedure FConstKRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'K', 5);
    P.Validate(FConstK, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FConstK, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=2;1|1|5|k=K|init|true|42|C|1.5|d=|;2|1|2|k=K|init|true|42|C|1.5|d=|trig log:val Parent;val Kind;val Amount;OnInsert e=2 x=2 a=2;');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltOneNoRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    P.Validate(FFiltOne, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltOne, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=1;1|1|7|k=A|init|true|42|C|1.5|d=|trig log:val Parent;val Kind;val Amount;OnInsert e=1 x=1 a=7;');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltOneRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'A', 5);
    P.Validate(FFiltOne, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltOne, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=2;1|1|5|k=A|init|true|42|C|1.5|d=|;2|1|2|k=A|init|true|42|C|1.5|d=|trig log:val Parent;val Kind;val Amount;OnInsert e=2 x=2 a=2;');
    Observer.Verify();
  end;

  // CLAIM: a filter condition or FlowFilter writes these values, or refuses with the filter text:
  //   'A|B', 'B|A', 'F|A..C', 'A..C&<>B' write A; 'B'..'D', 'B..', '>=B', 'D..E|B..C' write B;
  //   '..C', '<=C', 'D..E|..C', 'A..C&<>A', '<>A&A..C' write C; '' writes blank;
  //   number filters: '7|3' writes 3, '9|4' writes 4, '9|2..4' writes 2, '>=4' and '<=4' write 4;
  //   <>, <, > and wildcard filters (also combined with |) give the filter error.
  [Test]
  procedure FFiltOrNoRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    P.Validate(FFiltOr, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltOr, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=1;1|1|7|k=A|init|true|42|C|1.5|d=|trig log:val Parent;val Kind;val Amount;OnInsert e=1 x=1 a=7;');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltOrRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'A', 5);
    P.Validate(FFiltOr, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltOr, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=2;1|1|5|k=A|init|true|42|C|1.5|d=|;2|1|2|k=A|init|true|42|C|1.5|d=|trig log:val Parent;val Kind;val Amount;OnInsert e=2 x=2 a=2;');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltRngNoRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    P.Validate(FFiltRng, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltRng, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=1;1|1|7|k=B|init|true|42|C|1.5|d=|trig log:val Parent;val Kind;val Amount;OnInsert e=1 x=1 a=7;');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltRngRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'C', 5);
    P.Validate(FFiltRng, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltRng, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=2;1|1|5|k=C|init|true|42|C|1.5|d=|;2|1|2|k=B|init|true|42|C|1.5|d=|trig log:val Parent;val Kind;val Amount;OnInsert e=2 x=2 a=2;');
    Observer.Verify();
  end;

  [Test]
  procedure FBoolNoRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    P.Validate(FBool, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FBool, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=1;1|1|7|k=|init|false|42|C|1.5|d=|trig log:val Parent;val Amount;OnInsert e=1 x=1 a=7;');
    Observer.Verify();
  end;

  [Test]
  procedure FBoolRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'A', 5);
    P.Validate(FBool, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FBool, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=2;1|1|5|k=A|init|true|42|C|1.5|d=|;2|1|7|k=|init|false|42|C|1.5|d=|trig log:val Parent;val Amount;OnInsert e=2 x=2 a=7;');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltBlankNoRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    P.Validate(FFiltBlank, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltBlank, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=1;1|1|7|k=|init|true|42|C|1.5|d=|trig log:val Parent;val Kind;val Amount;OnInsert e=1 x=1 a=7;');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltBlankRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, '', 5);
    P.Validate(FFiltBlank, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltBlank, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=2;1|1|5|k=|init|true|42|C|1.5|d=|;2|1|2|k=|init|true|42|C|1.5|d=|trig log:val Parent;val Kind;val Amount;OnInsert e=2 x=2 a=2;');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltNotBlankNoRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    asserterror begin P.Validate(FFiltNotBlank, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'Cannot validate FlowField. The expression ''<>'''''' must be a single value or an inclusive range of permitted values such as A..Z.');
    Observer.Expect('err|code', 'DB:Ok');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltNotBlankRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'A', 5);
    asserterror begin P.Validate(FFiltNotBlank, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'Cannot validate FlowField. The expression ''<>'''''' must be a single value or an inclusive range of permitted values such as A..Z.');
    Observer.Expect('err|code', 'DB:Ok');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltUpNoRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    P.Validate(FFiltUp, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltUp, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=1;1|1|7|k=C|init|true|42|C|1.5|d=|trig log:val Parent;val Kind;val Amount;OnInsert e=1 x=1 a=7;');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltUpRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'A', 5);
    P.Validate(FFiltUp, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltUp, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=2;1|1|5|k=A|init|true|42|C|1.5|d=|;2|1|2|k=C|init|true|42|C|1.5|d=|trig log:val Parent;val Kind;val Amount;OnInsert e=2 x=2 a=2;');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltDownNoRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    P.Validate(FFiltDown, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltDown, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=1;1|1|7|k=B|init|true|42|C|1.5|d=|trig log:val Parent;val Kind;val Amount;OnInsert e=1 x=1 a=7;');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltDownRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'C', 5);
    P.Validate(FFiltDown, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltDown, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=2;1|1|5|k=C|init|true|42|C|1.5|d=|;2|1|2|k=B|init|true|42|C|1.5|d=|trig log:val Parent;val Kind;val Amount;OnInsert e=2 x=2 a=2;');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltWildNoRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    asserterror begin P.Validate(FFiltWild, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'Cannot validate FlowField. The expression ''A*'' must be a single value or an inclusive range of permitted values such as A..Z.');
    Observer.Expect('err|code', 'DB:Ok');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltWildRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'A', 5);
    asserterror begin P.Validate(FFiltWild, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'Cannot validate FlowField. The expression ''A*'' must be a single value or an inclusive range of permitted values such as A..Z.');
    Observer.Expect('err|code', 'DB:Ok');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltCaseNoRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    asserterror begin P.Validate(FFiltCase, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'Cannot validate FlowField. The expression ''@A'' must be a single value or an inclusive range of permitted values such as A..Z.');
    Observer.Expect('err|code', 'DB:Ok');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltCaseRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'A', 5);
    asserterror begin P.Validate(FFiltCase, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'Cannot validate FlowField. The expression ''@A'' must be a single value or an inclusive range of permitted values such as A..Z.');
    Observer.Expect('err|code', 'DB:Ok');
    Observer.Verify();
  end;

  [Test]
  procedure FlowOneNoRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    P.SetRange("Kind Filter", 'A'); P.Validate(FFlow, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFlow, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=1;1|1|7|k=A|init|true|42|C|1.5|d=|trig log:val Parent;val Kind;val Amount;OnInsert e=1 x=1 a=7;');
    Observer.Verify();
  end;

  [Test]
  procedure FlowOneEqual()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'A', 5);
    P.SetRange("Kind Filter", 'A'); P.CalcFields(FFlow); P.Validate(FFlow, P.FFlow);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFlow, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=5 rows=n=1;1|1|5|k=A|init|true|42|C|1.5|d=| log:');
    Observer.Verify();
  end;

  [Test]
  procedure FlowRangeNoRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    P.SetRange("Kind Filter", 'A', 'C'); P.Validate(FFlow, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFlow, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=1;1|1|7|k=A|init|true|42|C|1.5|d=|trig log:val Parent;val Kind;val Amount;OnInsert e=1 x=1 a=7;');
    Observer.Verify();
  end;

  [Test]
  procedure FlowRangeEqual()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'A', 5);
    P.SetRange("Kind Filter", 'A', 'C'); P.CalcFields(FFlow); P.Validate(FFlow, P.FFlow);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFlow, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=5 rows=n=1;1|1|5|k=A|init|true|42|C|1.5|d=| log:');
    Observer.Verify();
  end;

  [Test]
  procedure FlowOrNoRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    P.SetFilter("Kind Filter", 'A|B'); P.Validate(FFlow, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFlow, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=1;1|1|7|k=A|init|true|42|C|1.5|d=|trig log:val Parent;val Kind;val Amount;OnInsert e=1 x=1 a=7;');
    Observer.Verify();
  end;

  [Test]
  procedure FlowOrEqual()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'A', 5);
    P.SetFilter("Kind Filter", 'A|B'); P.CalcFields(FFlow); P.Validate(FFlow, P.FFlow);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFlow, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=5 rows=n=1;1|1|5|k=A|init|true|42|C|1.5|d=| log:');
    Observer.Verify();
  end;

  [Test]
  procedure FlowNeNoRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    asserterror begin P.SetFilter("Kind Filter", '<>X'); P.Validate(FFlow, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'Cannot validate FlowField. The expression ''<>X'' must be a single value or an inclusive range of permitted values such as A..Z.');
    Observer.Expect('err|code', 'DB:Ok');
    Observer.Verify();
  end;

  [Test]
  procedure FlowNeEqual()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'A', 5);
    P.SetFilter("Kind Filter", '<>X'); P.CalcFields(FFlow); P.Validate(FFlow, P.FFlow);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFlow, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=5 rows=n=1;1|1|5|k=A|init|true|42|C|1.5|d=| log:');
    Observer.Verify();
  end;

  [Test]
  procedure FlowUpNoRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    P.SetFilter("Kind Filter", '..C'); P.Validate(FFlow, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFlow, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=1;1|1|7|k=C|init|true|42|C|1.5|d=|trig log:val Parent;val Kind;val Amount;OnInsert e=1 x=1 a=7;');
    Observer.Verify();
  end;

  [Test]
  procedure FlowUpEqual()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'A', 5);
    P.SetFilter("Kind Filter", '..C'); P.CalcFields(FFlow); P.Validate(FFlow, P.FFlow);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFlow, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=5 rows=n=1;1|1|5|k=A|init|true|42|C|1.5|d=| log:');
    Observer.Verify();
  end;

  [Test]
  procedure FlowDownNoRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    P.SetFilter("Kind Filter", 'B..'); P.Validate(FFlow, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFlow, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=1;1|1|7|k=B|init|true|42|C|1.5|d=|trig log:val Parent;val Kind;val Amount;OnInsert e=1 x=1 a=7;');
    Observer.Verify();
  end;

  [Test]
  procedure FlowDownEqual()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'A', 5);
    P.SetFilter("Kind Filter", 'B..'); P.CalcFields(FFlow); P.Validate(FFlow, P.FFlow);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFlow, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=0 rows=n=1;1|1|5|k=A|init|true|42|C|1.5|d=| log:');
    Observer.Verify();
  end;

  [Test]
  procedure FlowWildNoRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    asserterror begin P.SetFilter("Kind Filter", 'A*'); P.Validate(FFlow, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'Cannot validate FlowField. The expression ''A*'' must be a single value or an inclusive range of permitted values such as A..Z.');
    Observer.Expect('err|code', 'DB:Ok');
    Observer.Verify();
  end;

  [Test]
  procedure FlowWildEqual()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'A', 5);
    P.SetFilter("Kind Filter", 'A*'); P.CalcFields(FFlow); P.Validate(FFlow, P.FFlow);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFlow, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=5 rows=n=1;1|1|5|k=A|init|true|42|C|1.5|d=| log:');
    Observer.Verify();
  end;

  [Test]
  procedure FlowBlankNoRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    P.SetRange("Kind Filter", ''); P.Validate(FFlow, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFlow, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=1;1|1|7|k=|init|true|42|C|1.5|d=|trig log:val Parent;val Kind;val Amount;OnInsert e=1 x=1 a=7;');
    Observer.Verify();
  end;

  [Test]
  procedure FlowBlankEqual()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'A', 5);
    P.SetRange("Kind Filter", ''); P.CalcFields(FFlow); P.Validate(FFlow, P.FFlow);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFlow, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=0 rows=n=1;1|1|5|k=A|init|true|42|C|1.5|d=| log:');
    Observer.Verify();
  end;

  [Test]
  procedure CodeOr()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    asserterror begin P.Validate(FCodeOr, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Code table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure CodeOrZero()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    P.Validate(FCodeOr, 0);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FCodeOr, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=0 rows=n=0 log:');
    Observer.Verify();
  end;

  [Test]
  procedure CodeConst()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    asserterror begin P.Validate(FCodeConst, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the SV Code table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  // CLAIM: a temporary parent writes its row into a temporary source record, the stored source rows stay.
  [Test]
  procedure TempRows()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'A', 5); Add(2, 'B', 5);
    T := P; T.Insert(); T.Validate(Full, 7); P.Full := T.Full;
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.Full, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=2;1|1|5|k=A|init|true|42|C|1.5|d=|;2|1|5|k=B|init|true|42|C|1.5|d=| log:val Parent;val Amount;OnInsert e=1 x=1 a=-3;');
    Observer.Verify();
  end;

  [Test]
  procedure TempConstK()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); 
    T := P; T.Insert(); T.Validate(FConstK, 7); P.FConstK := T.FConstK;
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FConstK, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=n=0 log:val Parent;val Kind;val Amount;OnInsert e=1 x=1 a=7;');
    Observer.Verify();
  end;

  [Test]
  procedure TempTwice()
  var P: Record "SVO Parent"; T: Record "SVO Parent" temporary;
  begin
    Init(P); Add(1, 'A', 5); T := P; T.Insert();
    T.Validate(Full, 7); T.Validate(Full, 9);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(T.Full, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=9 rows=n=1;1|1|5|k=A|init|true|42|C|1.5|d=| log:val Parent;val Amount;OnInsert e=1 x=1 a=2;val Parent;val Amount;OnInsert e=1 x=1 a=4;');
    Observer.Verify();
  end;

  // CLAIM: a <>, <, > or wildcard filter refuses with the filter text.
  [Test]
  procedure FFiltNeNoRowsDiff()
  var P: Record "SVO Parent";
  begin
    Init(P);
    asserterror begin P.Validate(FFiltNe, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'Cannot validate FlowField. The expression ''<>X'' must be a single value or an inclusive range of permitted values such as A..Z.');
    Observer.Expect('err|code', 'DB:Ok');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltNeRowsEqual()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 'A', 5);
    P.Validate(FFiltNe, 5);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltNe, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=5 rows=n=1;1|1|5|k=A|init|true|42|C|1.5|d=| log:');
    Observer.Verify();
  end;

  [Test]
  procedure FullNoRowsZero()
  var P: Record "SVO Parent";
  begin
    Init(P); 
    P.Validate(Full, 0);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.Full, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=0 rows=n=0 log:');
    Observer.Verify();
  end;

  [Test]
  procedure FConstKNoRowsZero()
  var P: Record "SVO Parent";
  begin
    Init(P); 
    P.Validate(FConstK, 0);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FConstK, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=0 rows=n=0 log:');
    Observer.Verify();
  end;

  [Test]
  procedure FConstKRowsEqual()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 'K', 5);
    P.Validate(FConstK, 5);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FConstK, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=5 rows=n=1;1|1|5|k=K|init|true|42|C|1.5|d=| log:');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltOneNoRowsZero()
  var P: Record "SVO Parent";
  begin
    Init(P); 
    P.Validate(FFiltOne, 0);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltOne, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=0 rows=n=0 log:');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltOneRowsEqual()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 'A', 5);
    P.Validate(FFiltOne, 5);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltOne, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=5 rows=n=1;1|1|5|k=A|init|true|42|C|1.5|d=| log:');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltOrNoRowsZero()
  var P: Record "SVO Parent";
  begin
    Init(P); 
    P.Validate(FFiltOr, 0);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltOr, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=0 rows=n=0 log:');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltOrRowsEqual()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 'A', 5);
    P.Validate(FFiltOr, 5);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltOr, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=5 rows=n=1;1|1|5|k=A|init|true|42|C|1.5|d=| log:');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltRngNoRowsZero()
  var P: Record "SVO Parent";
  begin
    Init(P); 
    P.Validate(FFiltRng, 0);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltRng, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=0 rows=n=0 log:');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltRngRowsEqual()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 'C', 5);
    P.Validate(FFiltRng, 5);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltRng, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=5 rows=n=1;1|1|5|k=C|init|true|42|C|1.5|d=| log:');
    Observer.Verify();
  end;

  [Test]
  procedure FBoolNoRowsZero()
  var P: Record "SVO Parent";
  begin
    Init(P); 
    P.Validate(FBool, 0);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FBool, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=0 rows=n=0 log:');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltBlankNoRowsZero()
  var P: Record "SVO Parent";
  begin
    Init(P); 
    P.Validate(FFiltBlank, 0);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltBlank, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=0 rows=n=0 log:');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltBlankRowsEqual()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, '', 5);
    P.Validate(FFiltBlank, 5);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltBlank, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=5 rows=n=1;1|1|5|k=|init|true|42|C|1.5|d=| log:');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltNeNoRowsZero()
  var P: Record "SVO Parent";
  begin
    Init(P); 
    P.Validate(FFiltNe, 0);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFiltNe, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=0 rows=n=0 log:');
    Observer.Verify();
  end;

  [Test]
  procedure NegEqualRows()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 'A', 5); Add(2, 'B', 5);
    P.Validate(NegFull, -10);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.NegFull, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=-10 rows=n=2;1|1|5|k=A|init|true|42|C|1.5|d=|;2|1|5|k=B|init|true|42|C|1.5|d=| log:');
    Observer.Verify();
  end;

  [Test]
  procedure FFiltNeRowsDiff()
  var P: Record "SVO Parent";
  begin
    Init(P); Add(1, 'A', 5);
    asserterror begin P.Validate(FFiltNe, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'Cannot validate FlowField. The expression ''<>X'' must be a single value or an inclusive range of permitted values such as A..Z.');
    Observer.Expect('err|code', 'DB:Ok');
    Observer.Verify();
  end;
}

codeunit 87611 "SVO Auto"
{
  Subtype = Test;
  TestPermissions = Disabled;

  var
    Observer: Codeunit "Probe Observer";

  local procedure Rows() T: Text
  var S: Record "SV Auto";
  begin T := 'n=' + Format(S.Count()); if S.FindSet() then repeat T += ';' + Format(S."Entry No.") + '|' + Format(S.Amount, 0, 9); until S.Next() = 0; end;
  local procedure Fill(N: Integer)
  var S: Record "SV Auto";
  begin S.Init(); S."Entry No." := 0; S."Parent No." := 1; S.Amount := N; S.Insert(); end;
  local procedure Offsets() T: Text
  var S: Record "SV Auto"; First: Integer;
  begin if S.FindFirst() then First := S."Entry No."; if S.FindSet() then repeat if T <> '' then T += ';'; T += Format(S."Entry No." - First) + '|' + Format(S.Amount, 0, 9); until S.Next() = 0; end;

  // CLAIM: the new row takes the last Entry No. plus 1, also on an AutoIncrement key.
  [Test]
  procedure AutoFresh()
  var P: Record "SVO Parent"; S: Record "SV Auto";
  begin S.DeleteAll(); P.DeleteAll(); P."No." := 1; P.Insert(); P.Validate(FAuto, 7); Observer.Observe('r', Rows()); Observer.Expect('r', 'n=1;1|7'); Observer.Verify(); end;

  [Test]
  procedure AutoAfterDeleteAllAdded()
  var P: Record "SVO Parent"; S: Record "SV Auto";
  begin S.DeleteAll(); P.DeleteAll(); P."No." := 1; P.Insert(); Fill(1); Fill(2); Fill(3); S.DeleteAll(); P.Validate(FAuto, 7); Observer.Observe('r', Rows()); Observer.Expect('r', 'n=1;1|7'); Observer.Verify(); end;

  [Test]
  procedure AutoAfterDeleteLast()
  var P: Record "SVO Parent"; S: Record "SV Auto";
  begin S.DeleteAll(); P.DeleteAll(); P."No." := 1; P.Insert(); Fill(1); Fill(2); Fill(3); S.FindLast(); S.Delete(); P.Validate(FAuto, 7); Fill(9); Observer.Observe('r', Offsets()); Observer.Expect('r', '0|1;1|2;2|4;3|9'); Observer.Verify(); end;

  [Test]
  procedure AutoThenFill()
  var P: Record "SVO Parent"; S: Record "SV Auto";
  begin S.DeleteAll(); P.DeleteAll(); P."No." := 1; P.Insert(); S.Init(); S."Entry No." := 1000000; S."Parent No." := 2; S.Insert(); P.Validate(FAuto, 7); Fill(9); Observer.Observe('r', Rows()); Observer.Expect('r', 'n=3;1000000|0;1000001|7;1000002|9'); Observer.Verify(); end;
}

table 87608 "SVO Rel" { DataClassification = SystemMetadata; fields { field(1; "No."; Integer) { } } keys { key(PK; "No.") { } } }

table 87609 "SV Rel" { DataClassification = SystemMetadata; fields { field(1; "Entry No."; Integer) { } field(2; "Parent No."; Integer) { TableRelation = "SVO Rel"; trigger OnValidate() begin end; } field(3; Amount; Decimal) { trigger OnValidate() begin "Parent No." := 77; end; } } keys { key(PK; "Entry No.") { } } }

table 87610 "SVO P2" { DataClassification = SystemMetadata; fields { field(1; "No."; Integer) { } field(2; Trace; Text[20]) { }
 field(10; FRel; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Rel".Amount where("Parent No." = field("No."))); }
 field(11; FCodeHook; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Code".Amount where("Parent No." = field("No.")));
   trigger OnValidate() begin Error('OnValidate ran %1', FCodeHook); end; }
 field(12; FFillHook; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Code".Amount where("Parent No." = field("No.")));
   trigger OnValidate() var S: Record "SV Code"; begin S.K1 := 'H'; S."Parent No." := "No."; S.Amount := FFillHook; S.Insert(); end; }
 field(13; FCodeNe; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Code".Amount where("Parent No." = field("No."), K1 = filter(<>'X'))); }
 field(14; FBA; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter('B|A'))); }
 field(15; FMix; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter('F|A..C'))); }
 field(16; FOrNe; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter('B|<>X'))); }
 field(17; FNeOr; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter('<>X|B'))); }
 field(18; FAnd; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter('A..C&<>B'))); }
 field(19; FRev; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where(Kind = const('R'), "Parent No." = field("No."))); }
 field(20; FNum; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Num = filter('7|3'))); }
 field(21; FFlow; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Num = field("Num Filter"))); }
 field(30; "Num Filter"; Integer) { FieldClass = FlowFilter; } } keys { key(PK; "No.") { } } }

codeunit 87612 "SVO Edge"
{
  Subtype = Test;
  TestPermissions = Disabled;

  var
    Observer: Codeunit "Probe Observer";

  local procedure Init(var P: Record "SVO P2")
  var S: Record "SV Full"; L: Record "SVO Log"; R: Record "SV Rel"; C: Record "SV Code";
  begin Clear(Observer); S.DeleteAll(); R.DeleteAll(); C.DeleteAll(); P.DeleteAll(); P.Init(); P."No." := 1; P.Insert(); L.DeleteAll(); end;
  local procedure Rows() T: Text
  var S: Record "SV Full"; L: Record "SVO Log"; R: Record "SV Rel";
  begin if S.FindSet() then repeat T += ';' + Format(S."Entry No.") + '|k=' + S.Kind + '|num=' + Format(S.Num) + '|' + Format(S.Amount, 0, 9); until S.Next() = 0;
    if R.FindSet() then repeat T += ';R' + Format(R."Entry No.") + '|' + Format(R."Parent No.") + '|' + Format(R.Amount, 0, 9); until R.Next() = 0;
    T += ' log:'; if L.FindSet() then repeat T += L.Msg + ';'; until L.Next() = 0;
  end;

  [Test]
  procedure NewRowRunsTheTableRelationCheck()
  var P: Record "SVO P2"; C: Record "SV Code";
  begin
    Init(P);
    asserterror begin P.Validate(FRel, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The field Parent No. of table SV Rel contains a value (1) that cannot be found in the related table (SVO Rel).');
    Observer.Expect('err|code', 'DB:PrimRecordNotFound');
    Observer.Verify();
  end;

  [Test]
  procedure UnchangedSumSkipsTheTableRelationCheck()
  var P: Record "SVO P2"; C: Record "SV Code";
  begin
    Init(P);
    P.Validate(FRel, 0);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2 coderows=%3', Format(P.FRel, 0, 9), Rows(), C.Count()));
    Observer.Expect('r', 'ok v=0 rows= log: coderows=0');
    Observer.Verify();
  end;

  // CLAIM: OnValidate of the FlowField runs before the row is written and before the source key error.
  [Test]
  procedure FlowFieldOnValidateErrorComesBeforeTheSourceKeyError()
  var P: Record "SVO P2"; C: Record "SV Code";
  begin
    Init(P);
    asserterror begin P.Validate(FCodeHook, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'OnValidate ran 7');
    Observer.Expect('err|code', 'Dialog');
    Observer.Verify();
  end;

  [Test]
  procedure FlowFieldOnValidateRowsCountBeforeTheWrite()
  var P: Record "SVO P2"; C: Record "SV Code";
  begin
    Init(P);
    P.Validate(FFillHook, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2 coderows=%3', Format(P.FFillHook, 0, 9), Rows(), C.Count()));
    Observer.Expect('r', 'ok v=7 rows= log: coderows=1');
    Observer.Verify();
  end;

  // CLAIM: the filter error comes before the source key error.
  [Test]
  procedure NotEqualFilterErrorComesBeforeTheSourceKeyError()
  var P: Record "SVO P2"; C: Record "SV Code";
  begin
    Init(P);
    asserterror begin P.Validate(FCodeNe, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'Cannot validate FlowField. The expression ''<>X'' must be a single value or an inclusive range of permitted values such as A..Z.');
    Observer.Expect('err|code', 'DB:Ok');
    Observer.Verify();
  end;

  [Test]
  procedure OrFilterBOrAWritesA()
  var P: Record "SVO P2"; C: Record "SV Code";
  begin
    Init(P);
    P.Validate(FBA, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2 coderows=%3', Format(P.FBA, 0, 9), Rows(), C.Count()));
    Observer.Expect('r', 'ok v=7 rows=;1|k=A|num=42|7 log:val Parent;val Kind;val Amount;OnInsert e=1 x=1 a=7; coderows=0');
    Observer.Verify();
  end;

  [Test]
  procedure OrFilterFOrRangeAToCWritesA()
  var P: Record "SVO P2"; C: Record "SV Code";
  begin
    Init(P);
    P.Validate(FMix, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2 coderows=%3', Format(P.FMix, 0, 9), Rows(), C.Count()));
    Observer.Expect('r', 'ok v=7 rows=;1|k=A|num=42|7 log:val Parent;val Kind;val Amount;OnInsert e=1 x=1 a=7; coderows=0');
    Observer.Verify();
  end;

  [Test]
  procedure OrFilterWithNotEqualLastRefuses()
  var P: Record "SVO P2"; C: Record "SV Code";
  begin
    Init(P);
    asserterror begin P.Validate(FOrNe, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'Cannot validate FlowField. The expression ''B|<>X'' must be a single value or an inclusive range of permitted values such as A..Z.');
    Observer.Expect('err|code', 'DB:Ok');
    Observer.Verify();
  end;

  [Test]
  procedure OrFilterWithNotEqualFirstRefuses()
  var P: Record "SVO P2"; C: Record "SV Code";
  begin
    Init(P);
    asserterror begin P.Validate(FNeOr, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'Cannot validate FlowField. The expression ''<>X|B'' must be a single value or an inclusive range of permitted values such as A..Z.');
    Observer.Expect('err|code', 'DB:Ok');
    Observer.Verify();
  end;

  [Test]
  procedure RangeWithoutBWritesA()
  var P: Record "SVO P2"; C: Record "SV Code";
  begin
    Init(P);
    P.Validate(FAnd, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2 coderows=%3', Format(P.FAnd, 0, 9), Rows(), C.Count()));
    Observer.Expect('r', 'ok v=7 rows=;1|k=A|num=42|7 log:val Parent;val Kind;val Amount;OnInsert e=1 x=1 a=7; coderows=0');
    Observer.Verify();
  end;

  [Test]
  procedure ConstConditionBeforeTheLinkWritesItsValue()
  var P: Record "SVO P2"; C: Record "SV Code";
  begin
    Init(P);
    P.Validate(FRev, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2 coderows=%3', Format(P.FRev, 0, 9), Rows(), C.Count()));
    Observer.Expect('r', 'ok v=7 rows=;1|k=R|num=42|7 log:val Parent;val Kind;val Amount;OnInsert e=1 x=1 a=7; coderows=0');
    Observer.Verify();
  end;

  [Test]
  procedure NumberOrFilterSevenOrThreeWritesThree()
  var P: Record "SVO P2"; C: Record "SV Code";
  begin
    Init(P);
    P.Validate(FNum, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2 coderows=%3', Format(P.FNum, 0, 9), Rows(), C.Count()));
    Observer.Expect('r', 'ok v=7 rows=;1|k=|num=3|7 log:val Parent;val Amount;OnInsert e=1 x=1 a=7; coderows=0');
    Observer.Verify();
  end;

  [Test]
  procedure NumberFlowFilterNineOrFourWritesFour()
  var P: Record "SVO P2"; C: Record "SV Code";
  begin
    Init(P);
    P.SetFilter("Num Filter", '9|4'); P.Validate(FFlow, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2 coderows=%3', Format(P.FFlow, 0, 9), Rows(), C.Count()));
    Observer.Expect('r', 'ok v=7 rows=;1|k=|num=4|7 log:val Parent;val Amount;OnInsert e=1 x=1 a=7; coderows=0');
    Observer.Verify();
  end;

  [Test]
  procedure NumberFlowFilterNotEqualRefuses()
  var P: Record "SVO P2"; C: Record "SV Code";
  begin
    Init(P);
    asserterror begin P.SetFilter("Num Filter", '<>4'); P.Validate(FFlow, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'Cannot validate FlowField. The expression ''<>4'' must be a single value or an inclusive range of permitted values such as A..Z.');
    Observer.Expect('err|code', 'DB:Ok');
    Observer.Verify();
  end;

  [Test]
  procedure NumberFlowFilterGreaterThanRefuses()
  var P: Record "SVO P2"; C: Record "SV Code";
  begin
    Init(P);
    asserterror begin P.SetFilter("Num Filter", '>4'); P.Validate(FFlow, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'Cannot validate FlowField. The expression ''>4'' must be a single value or an inclusive range of permitted values such as A..Z.');
    Observer.Expect('err|code', 'DB:Ok');
    Observer.Verify();
  end;

  [Test]
  procedure NumberFlowFilterOrWithRangeWritesTwo()
  var P: Record "SVO P2"; C: Record "SV Code";
  begin
    Init(P);
    P.SetFilter("Num Filter", '9|2..4'); P.Validate(FFlow, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2 coderows=%3', Format(P.FFlow, 0, 9), Rows(), C.Count()));
    Observer.Expect('r', 'ok v=7 rows=;1|k=|num=2|7 log:val Parent;val Amount;OnInsert e=1 x=1 a=7; coderows=0');
    Observer.Verify();
  end;
}

table 87611 "SV Cap" { DataClassification = SystemMetadata; Caption = 'Cap Source'; fields { field(1; K1; Code[10]) { } field(2; "Parent No."; Integer) { } field(3; Amount; Decimal) { } } keys { key(PK; K1) { } } }

table 87612 "SVO P3" { DataClassification = SystemMetadata; fields { field(1; "No."; Integer) { } field(10; FLe; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter('<=C'))); } field(11; FGe; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter('>=B'))); } field(12; FLt; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter('<C'))); } field(13; FGt; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter('>B'))); } field(14; FAndLow; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter('A..C&<>A'))); } field(15; FAndNeFirst; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter('<>A&A..C'))); } field(16; FRanges; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter('D..E|B..C'))); } field(17; FOpenOr; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter('D..E|..C'))); } field(18; FNotWild; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Kind = filter('<>A*'))); } field(30; FCap; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Cap".Amount where("Parent No." = field("No."))); } field(31; FRel; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Rel".Amount where("Parent No." = field("No."))); } field(32; FAuto; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Auto".Amount where("Parent No." = field("No."))); } field(33; FFlow; Decimal) { FieldClass = FlowField; CalcFormula = sum("SV Full".Amount where("Parent No." = field("No."), Num = field("Num Filter"))); } field(40; "Num Filter"; Integer) { FieldClass = FlowFilter; } } keys { key(PK; "No.") { } } }

codeunit 87613 "SVO Edge2"
{
  Subtype = Test;
  TestPermissions = Disabled;

  var
    Observer: Codeunit "Probe Observer";

  local procedure Init(var P: Record "SVO P3")
  var S: Record "SV Full"; L: Record "SVO Log"; A: Record "SV Auto";
  begin Clear(Observer); S.DeleteAll(); A.DeleteAll(); P.DeleteAll(); P.Init(); P."No." := 1; P.Insert(); L.DeleteAll(); end;
  local procedure Rows() T: Text
  var S: Record "SV Full"; A: Record "SV Auto";
  begin if S.FindSet() then repeat T += ';' + Format(S."Entry No.") + '|k=' + S.Kind + '|num=' + Format(S.Num) + '|' + Format(S.Amount, 0, 9); until S.Next() = 0;
    if A.FindSet() then repeat T += ';A' + Format(A."Entry No.") + '|' + Format(A.Amount, 0, 9); until A.Next() = 0;
  end;

  [Test]
  procedure AtMostCFilterWritesC()
  var P: Record "SVO P3"; T: Record "SVO P3" temporary; A: Record "SV Auto";
  begin
    Init(P);
    P.Validate(FLe, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FLe, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=;1|k=C|num=42|7');
    Observer.Verify();
  end;

  [Test]
  procedure AtLeastBFilterWritesB()
  var P: Record "SVO P3"; T: Record "SVO P3" temporary; A: Record "SV Auto";
  begin
    Init(P);
    P.Validate(FGe, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FGe, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=;1|k=B|num=42|7');
    Observer.Verify();
  end;

  [Test]
  procedure LessThanCFilterRefuses()
  var P: Record "SVO P3"; T: Record "SVO P3" temporary; A: Record "SV Auto";
  begin
    Init(P);
    asserterror begin P.Validate(FLt, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'Cannot validate FlowField. The expression ''<C'' must be a single value or an inclusive range of permitted values such as A..Z.');
    Observer.Expect('err|code', 'DB:Ok');
    Observer.Verify();
  end;

  [Test]
  procedure GreaterThanBFilterRefuses()
  var P: Record "SVO P3"; T: Record "SVO P3" temporary; A: Record "SV Auto";
  begin
    Init(P);
    asserterror begin P.Validate(FGt, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'Cannot validate FlowField. The expression ''>B'' must be a single value or an inclusive range of permitted values such as A..Z.');
    Observer.Expect('err|code', 'DB:Ok');
    Observer.Verify();
  end;

  [Test]
  procedure RangeAToCWithoutAWritesC()
  var P: Record "SVO P3"; T: Record "SVO P3" temporary; A: Record "SV Auto";
  begin
    Init(P);
    P.Validate(FAndLow, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FAndLow, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=;1|k=C|num=42|7');
    Observer.Verify();
  end;

  [Test]
  procedure NotAAndRangeAToCWritesC()
  var P: Record "SVO P3"; T: Record "SVO P3" temporary; A: Record "SV Auto";
  begin
    Init(P);
    P.Validate(FAndNeFirst, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FAndNeFirst, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=;1|k=C|num=42|7');
    Observer.Verify();
  end;

  [Test]
  procedure TwoRangesWriteTheLowerStart()
  var P: Record "SVO P3"; T: Record "SVO P3" temporary; A: Record "SV Auto";
  begin
    Init(P);
    P.Validate(FRanges, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FRanges, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=;1|k=B|num=42|7');
    Observer.Verify();
  end;

  [Test]
  procedure OpenRangeInOrFilterWritesC()
  var P: Record "SVO P3"; T: Record "SVO P3" temporary; A: Record "SV Auto";
  begin
    Init(P);
    P.Validate(FOpenOr, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FOpenOr, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=;1|k=C|num=42|7');
    Observer.Verify();
  end;

  [Test]
  procedure NotEqualWildcardFilterRefuses()
  var P: Record "SVO P3"; T: Record "SVO P3" temporary; A: Record "SV Auto";
  begin
    Init(P);
    asserterror begin P.Validate(FNotWild, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'Cannot validate FlowField. The expression ''<>A*'' must be a single value or an inclusive range of permitted values such as A..Z.');
    Observer.Expect('err|code', 'DB:Ok');
    Observer.Verify();
  end;

  // CLAIM: the source key error names the table caption.
  [Test]
  procedure SourceKeyErrorNamesTheTableCaption()
  var P: Record "SVO P3"; T: Record "SVO P3" temporary; A: Record "SV Auto";
  begin
    Init(P);
    asserterror begin P.Validate(FCap, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The primary key in the Cap Source table can contain only one field, and its type must be Integer.');
    Observer.Expect('err|code', 'FlowFieldValidation');
    Observer.Verify();
  end;

  [Test]
  procedure TemporaryParentRunsTheTableRelationCheck()
  var P: Record "SVO P3"; T: Record "SVO P3" temporary; A: Record "SV Auto";
  begin
    Init(P);
    asserterror begin T := P; T.Insert(); T.Validate(FRel, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'The field Parent No. of table SV Rel contains a value (1) that cannot be found in the related table (SVO Rel).');
    Observer.Expect('err|code', 'DB:PrimRecordNotFound');
    Observer.Verify();
  end;

  [Test]
  procedure TemporaryParentEmptyAutoIncrementSource()
  var P: Record "SVO P3"; T: Record "SVO P3" temporary; A: Record "SV Auto";
  begin
    Init(P);
    T := P; T.Insert(); T.Validate(FAuto, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(T.FAuto, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=');
    Observer.Verify();
  end;

  [Test]
  procedure TemporaryParentFilledAutoIncrementSource()
  var P: Record "SVO P3"; T: Record "SVO P3" temporary; A: Record "SV Auto";
  begin
    Init(P);
    A.Init(); A."Entry No." := 9; A."Parent No." := 1; A.Amount := 2; A.Insert(); T := P; T.Insert(); T.Validate(FAuto, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(T.FAuto, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=;A9|2');
    Observer.Verify();
  end;

  [Test]
  procedure NumberFlowFilterLessThanRefuses()
  var P: Record "SVO P3"; T: Record "SVO P3" temporary; A: Record "SV Auto";
  begin
    Init(P);
    asserterror begin P.SetFilter("Num Filter", '<5'); P.Validate(FFlow, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'Cannot validate FlowField. The expression ''<5'' must be a single value or an inclusive range of permitted values such as A..Z.');
    Observer.Expect('err|code', 'DB:Ok');
    Observer.Verify();
  end;

  [Test]
  procedure NumberFlowFilterAtLeastFourWritesFour()
  var P: Record "SVO P3"; T: Record "SVO P3" temporary; A: Record "SV Auto";
  begin
    Init(P);
    P.SetFilter("Num Filter", '>=4'); P.Validate(FFlow, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFlow, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=;1|k=|num=4|7');
    Observer.Verify();
  end;

  [Test]
  procedure NumberFlowFilterAtMostFourWritesFour()
  var P: Record "SVO P3"; T: Record "SVO P3" temporary; A: Record "SV Auto";
  begin
    Init(P);
    P.SetFilter("Num Filter", '<=4'); P.Validate(FFlow, 7);
    Observer.Observe('r', StrSubstNo('ok v=%1 rows=%2', Format(P.FFlow, 0, 9), Rows()));
    Observer.Expect('r', 'ok v=7 rows=;1|k=|num=4|7');
    Observer.Verify();
  end;

  [Test]
  procedure NumberFlowFilterTwoNotEqualsRefuses()
  var P: Record "SVO P3"; T: Record "SVO P3" temporary; A: Record "SV Auto";
  begin
    Init(P);
    asserterror begin P.SetFilter("Num Filter", '<>4&<>5'); P.Validate(FFlow, 7); end;
    Observer.ObserveError('err');
    Observer.Expect('err|text', 'Cannot validate FlowField. The expression ''<4|>5'' must be a single value or an inclusive range of permitted values such as A..Z.');
    Observer.Expect('err|code', 'DB:Ok');
    Observer.Verify();
  end;
}

codeunit 87614 "SVO After"
{
  Subtype = Test;
  TestPermissions = Disabled;

  var
    Observer: Codeunit "Probe Observer";

  local procedure Add(N: Integer; A: Decimal)
  var S: Record "SV Code";
  begin S.K1 := 'R' + Format(N); S."Parent No." := 1; S.Amount := A; S.Insert(); end;

  // CLAIM: after an error the FlowField keeps the value from before the Validate.
  [Test]
  procedure AfterKeyErr()
  var P: Record "SVO Parent"; S: Record "SV Code"; F: Record "SV Full";
  begin
    S.DeleteAll(); F.DeleteAll(); P.DeleteAll(); P."No." := 1; P.Insert();
    P.FCode := 3; asserterror P.Validate(FCode, 7);
    Observer.Observe('r', StrSubstNo('v=%1 code=%2 msg=%3', Format(P.FCode, 0, 9), GetLastErrorCode(), GetLastErrorText()));
    Observer.Expect('r', 'v=3 code=FlowFieldValidation msg=The primary key in the SV Code table can contain only one field, and its type must be Integer.');
    Observer.Verify();
  end;

  [Test]
  procedure AfterFilterErr()
  var P: Record "SVO Parent"; S: Record "SV Code"; F: Record "SV Full";
  begin
    S.DeleteAll(); F.DeleteAll(); P.DeleteAll(); P."No." := 1; P.Insert();
    P.FFiltWild := 3; asserterror P.Validate(FFiltWild, 7);
    Observer.Observe('r', StrSubstNo('v=%1 code=%2 msg=%3', Format(P.FFiltWild, 0, 9), GetLastErrorCode(), GetLastErrorText()));
    Observer.Expect('r', 'v=3 code=DB:Ok msg=Cannot validate FlowField. The expression ''A*'' must be a single value or an inclusive range of permitted values such as A..Z.');
    Observer.Verify();
  end;

  [Test]
  procedure AfterNegKeyErr()
  var P: Record "SVO Parent"; S: Record "SV Code"; F: Record "SV Full";
  begin
    S.DeleteAll(); F.DeleteAll(); P.DeleteAll(); P."No." := 1; P.Insert();
    asserterror P.Validate(NCode, 7);
    Observer.Observe('r', StrSubstNo('v=%1 code=%2 msg=%3', Format(P.NCode, 0, 9), GetLastErrorCode(), GetLastErrorText()));
    Observer.Expect('r', 'v=0 code=FlowFieldValidation msg=The primary key in the SV Code table can contain only one field, and its type must be Integer.');
    Observer.Verify();
  end;

  [Test]
  procedure AfterKeyErrOneArg()
  var P: Record "SVO Parent"; S: Record "SV Code"; F: Record "SV Full";
  begin
    S.DeleteAll(); F.DeleteAll(); P.DeleteAll(); P."No." := 1; P.Insert();
    Add(1, 5); P.FCode := 3; asserterror P.Validate(FCode);
    Observer.Observe('r', StrSubstNo('v=%1 code=%2 msg=%3', Format(P.FCode, 0, 9), GetLastErrorCode(), GetLastErrorText()));
    Observer.Expect('r', 'v=3 code=FlowFieldValidation msg=The primary key in the SV Code table can contain only one field, and its type must be Integer.');
    Observer.Verify();
  end;

  [Test]
  procedure AfterRelErr()
  var P: Record "SVO P3"; S: Record "SV Code"; F: Record "SV Full";
  begin
    S.DeleteAll(); F.DeleteAll(); P.DeleteAll(); P."No." := 1; P.Insert();
    P.FRel := 3; asserterror P.Validate(FRel, 7);
    Observer.Observe('r', StrSubstNo('v=%1 code=%2 msg=%3', Format(P.FRel, 0, 9), GetLastErrorCode(), GetLastErrorText()));
    Observer.Expect('r', 'v=3 code=DB:PrimRecordNotFound msg=The field Parent No. of table SV Rel contains a value (1) that cannot be found in the related table (SVO Rel).');
    Observer.Verify();
  end;
}

table 87614 "SVO Up Src" { DataClassification = SystemMetadata; fields { field(1; "Entry No."; Integer) { } field(2; "Parent No."; Integer) { } field(3; Amount; Decimal) { } field(4; Kind; Code[10]) { } field(5; "Posting Date"; Date) { } } keys { key(PK; "Entry No.") { } } }

table 87615 "SVO Up Parent"
{
  DataClassification = SystemMetadata;
  fields
  {
    field(1; "No."; Integer) { }
    field(2; "Kind Text"; Code[10]) { }
    field(3; "Kind Text 2"; Code[10]) { }
    field(4; "Date Filter"; Date) { FieldClass = FlowFilter; }
    field(5; "Kind Filter"; Code[10]) { FieldClass = FlowFilter; }
    field(6; "Kind Expr"; Code[20]) { }
    field(10; Upper; Decimal) { FieldClass = FlowField; CalcFormula = sum("SVO Up Src".Amount where("Parent No." = field("No."), "Posting Date" = field(upperlimit("Date Filter")))); }
    field(11; ConstField; Decimal) { FieldClass = FlowField; CalcFormula = sum("SVO Up Src".Amount where("Parent No." = field("No."), Kind = const('X'), Kind = field("Kind Text"))); }
    field(12; FieldField; Decimal) { FieldClass = FlowField; CalcFormula = sum("SVO Up Src".Amount where("Parent No." = field("No."), Kind = field("Kind Text"), Kind = field("Kind Text 2"))); }
    field(13; FilterField; Decimal) { FieldClass = FlowField; CalcFormula = sum("SVO Up Src".Amount where("Parent No." = field("No."), Kind = filter('X' .. 'Y'), Kind = field("Kind Text"))); }
    field(14; ConstFilter; Decimal) { FieldClass = FlowField; CalcFormula = sum("SVO Up Src".Amount where("Parent No." = field("No."), Kind = const('X'), Kind = filter('X' .. 'Y'))); }
    field(15; ConstConst; Decimal) { FieldClass = FlowField; CalcFormula = sum("SVO Up Src".Amount where("Parent No." = field("No."), Kind = const('X'), Kind = const('Y'))); }
    field(16; FlowConst; Decimal) { FieldClass = FlowField; CalcFormula = sum("SVO Up Src".Amount where("Parent No." = field("No."), Kind = field("Kind Filter"), Kind = const('X'))); }
    field(17; FilterFilter; Decimal) { FieldClass = FlowField; CalcFormula = sum("SVO Up Src".Amount where("Parent No." = field("No."), Kind = filter('A' .. 'X'), Kind = filter('X' .. 'Z'))); }
    field(18; LinkThenExpr; Decimal) { FieldClass = FlowField; CalcFormula = sum("SVO Up Src".Amount where("Parent No." = field("No."), Kind = field("Kind Text"), Kind = field(filter("Kind Expr")))); }
    field(19; ExprThenLink; Decimal) { FieldClass = FlowField; CalcFormula = sum("SVO Up Src".Amount where("Parent No." = field("No."), Kind = field(filter("Kind Expr")), Kind = field("Kind Text"))); }
  }
  keys { key(PK; "No.") { } }
}

// Every test runs four cases: without and with source rows, each with the value equal to the sum (d0) and the sum plus 100 (d100).
// c= gives what CalcFields returned (or its error code), then the value after Validate and the rows it wrote, or the error.
codeunit 87615 "SVO Upper"
{
  Subtype = Test;
  TestPermissions = Disabled;

  var
    Observer: Codeunit "Probe Observer";

  // CLAIM: an upperlimit() condition with a filter that has no upper bound raises CalcFields' error from Validate, at any value.
  [Test]
  procedure UpperLimitAfterDate()
  begin
    Check(Upper(1), ' r0d0:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r0d100:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r1d0:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r1d100:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter');
  end;

  [Test]
  procedure UpperLimitNotEqualDate()
  begin
    Check(Upper(2), ' r0d0:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r0d100:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r1d0:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r1d100:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter');
  end;

  [Test]
  procedure UpperLimitOneOfTwoDates()
  begin
    Check(Upper(3), ' r0d0:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r0d100:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r1d0:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r1d100:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter');
  end;

  [Test]
  procedure UpperLimitOpenRange()
  begin
    Check(Upper(4), ' r0d0:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r0d100:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r1d0:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r1d100:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter');
  end;

  // CLAIM: ..D and <=D write a row dated D.
  [Test]
  procedure UpperLimitRangeUpToDate()
  begin
    Check(Upper(5), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,,2501) r1d0:c=3,v3 r1d100:c=3,v103(4,1,100,,2501)');
  end;

  [Test]
  procedure UpperLimitBeforeDate()
  begin
    Check(Upper(6), ' r0d0:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r0d100:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r1d0:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r1d100:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter');
  end;

  [Test]
  procedure UpperLimitFromOrEqualDate()
  begin
    Check(Upper(7), ' r0d0:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r0d100:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r1d0:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r1d100:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter');
  end;

  [Test]
  procedure UpperLimitUpToOrEqualDate()
  begin
    Check(Upper(8), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,,2501) r1d0:c=3,v3 r1d100:c=3,v103(4,1,100,,2501)');
  end;

  [Test]
  procedure UpperLimitTwoDatesLaterFirst()
  begin
    Check(Upper(9), ' r0d0:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r0d100:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r1d0:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r1d100:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter');
  end;

  [Test]
  procedure UpperLimitAndExpression()
  begin
    Check(Upper(10), ' r0d0:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r0d100:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r1d0:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r1d100:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter');
  end;

  [Test]
  procedure UpperLimitRangeOrDate()
  begin
    Check(Upper(11), ' r0d0:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r0d100:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r1d0:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter r1d100:c=!DB:NotIntervalFilter,!DB:NotIntervalFilter');
  end;

  // CLAIM: D2..D1 writes a row dated D1.
  [Test]
  procedure UpperLimitReversedRange()
  begin
    Check(Upper(12), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,,1501) r1d0:c=1,v1 r1d100:c=1,v101(4,1,100,,1501)');
  end;

  // CLAIM: with two conditions on one field, the value equal to the sum writes no row.
  [Test]
  procedure ConstThenFieldSameValue()
  begin
    Check(Two(11, 'X', 'X'), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,X,) r1d0:c=5,v5 r1d100:c=5,v105(4,1,100,X,)');
  end;

  [Test]
  procedure ConstThenFieldOtherValue()
  begin
    Check(Two(11, 'Y', 'Y'), ' r0d0:c=0,v0 r0d100:c=0,!DB:Ok r1d0:c=0,v0 r1d100:c=0,!DB:Ok');
  end;

  [Test]
  procedure ConstThenFieldSecondTextOther()
  begin
    Check(Two(11, 'X', 'Y'), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,X,) r1d0:c=5,v5 r1d100:c=5,v105(4,1,100,X,)');
  end;

  [Test]
  procedure ConstThenFieldBlank()
  begin
    Check(Two(11, '', ''), ' r0d0:c=0,v0 r0d100:c=0,!DB:Ok r1d0:c=0,v0 r1d100:c=0,!DB:Ok');
  end;

  [Test]
  procedure FieldThenFieldBothX()
  begin
    Check(Two(12, 'X', 'X'), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,X,) r1d0:c=5,v5 r1d100:c=5,v105(4,1,100,X,)');
  end;

  [Test]
  procedure FieldThenFieldBothY()
  begin
    Check(Two(12, 'Y', 'Y'), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,Y,) r1d0:c=2,v2 r1d100:c=2,v102(4,1,100,Y,)');
  end;

  [Test]
  procedure FieldThenFieldDifferent()
  begin
    Check(Two(12, 'X', 'Y'), ' r0d0:c=0,v0 r0d100:c=0,!DB:Ok r1d0:c=0,v0 r1d100:c=0,!DB:Ok');
  end;

  [Test]
  procedure FieldThenFieldBlank()
  begin
    Check(Two(12, '', ''), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,,) r1d0:c=0,v0 r1d100:c=0,v100(4,1,100,,)');
  end;

  [Test]
  procedure FilterThenFieldX()
  begin
    Check(Two(13, 'X', 'X'), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,X,) r1d0:c=5,v5 r1d100:c=5,v105(4,1,100,X,)');
  end;

  [Test]
  procedure FilterThenFieldY()
  begin
    Check(Two(13, 'Y', 'Y'), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,Y,) r1d0:c=2,v2 r1d100:c=2,v102(4,1,100,Y,)');
  end;

  [Test]
  procedure FilterThenFieldOutside()
  begin
    Check(Two(13, 'Q', 'Q'), ' r0d0:c=0,v0 r0d100:c=0,!DB:Ok r1d0:c=0,v0 r1d100:c=0,!DB:Ok');
  end;

  [Test]
  procedure FilterThenFieldBlank()
  begin
    Check(Two(13, '', ''), ' r0d0:c=0,v0 r0d100:c=0,!DB:Ok r1d0:c=0,v0 r1d100:c=0,!DB:Ok');
  end;

  [Test]
  procedure ConstThenFilter()
  begin
    Check(Two(14, '', ''), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,X,) r1d0:c=7,v7 r1d100:c=7,v107(4,1,100,X,)');
  end;

  [Test]
  procedure ConstThenConst()
  begin
    Check(Two(15, '', ''), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,Y,) r1d0:c=2,v2 r1d100:c=2,v102(4,1,100,Y,)');
  end;

  [Test]
  procedure FlowFilterThenConstX()
  begin
    Check(Two(16, 'X', 'X'), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,X,) r1d0:c=5,v5 r1d100:c=5,v105(4,1,100,X,)');
  end;

  [Test]
  procedure FlowFilterThenConstY()
  begin
    Check(Two(16, 'Y', 'Y'), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,X,) r1d0:c=5,v5 r1d100:c=5,v105(4,1,100,X,)');
  end;

  [Test]
  procedure FlowFilterThenConstNoFilter()
  begin
    Check(Two(16, '', ''), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,X,) r1d0:c=5,v5 r1d100:c=5,v105(4,1,100,X,)');
  end;

  [Test]
  procedure FilterThenFilter()
  begin
    Check(Two(17, '', ''), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,X,) r1d0:c=7,v7 r1d100:c=7,v107(4,1,100,X,)');
  end;

  // CLAIM: field() and field(filter()) on one field: the order of the two conditions changes the result of another value.
  [Test]
  procedure LinkThenExprOtherValue()
  begin
    Check(Two(18, 'X', 'Y'), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,Y) r1d0:c=2,v2 r1d100:c=2,v102(4,1,100,Y)');
  end;

  [Test]
  procedure LinkThenExprOtherValueSwapped()
  begin
    Check(Two(18, 'Y', 'X'), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,X) r1d0:c=5,v5 r1d100:c=5,v105(4,1,100,X)');
  end;

  [Test]
  procedure LinkThenExprBlankExpr()
  begin
    Check(Two(18, 'X', ''), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,X) r1d0:c=5,v5 r1d100:c=5,v105(4,1,100,X)');
  end;

  [Test]
  procedure LinkThenExprBothBlank()
  begin
    Check(Two(18, '', ''), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,) r1d0:c=0,v0 r1d100:c=0,v100(4,1,100,)');
  end;

  [Test]
  procedure LinkThenExprOrFirst()
  begin
    Check(Two(18, 'X', 'X|Y'), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,X) r1d0:c=7,v7 r1d100:c=7,v107(4,1,100,X)');
  end;

  [Test]
  procedure LinkThenExprOrSecond()
  begin
    Check(Two(18, 'Y', 'X|Y'), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,X) r1d0:c=7,v7 r1d100:c=7,v107(4,1,100,X)');
  end;

  [Test]
  procedure LinkThenExprNotEqual()
  begin
    Check(Two(18, 'X', '<>X'), ' r0d0:c=0,v0 r0d100:c=0,!DB:Ok Cannot validate FlowField. The expression ''<>X'' must be a si r1d0:c=2,v2 r1d100:c=2,!DB:Ok Cannot validate FlowField. The expression ''<>X'' must be a si');
  end;

  [Test]
  procedure ExprThenLinkOtherValue()
  begin
    Check(Two(19, 'X', 'Y'), ' r0d0:c=0,v0 r0d100:c=0,!DB:Ok Cannot validate FlowField. The expression ''X&Y'' must be a si r1d0:c=0,v0 r1d100:c=0,!DB:Ok Cannot validate FlowField. The expression ''X&Y'' must be a si');
  end;

  [Test]
  procedure ExprThenLinkOtherValueSwapped()
  begin
    Check(Two(19, 'Y', 'X'), ' r0d0:c=0,v0 r0d100:c=0,!DB:Ok Cannot validate FlowField. The expression ''Y&X'' must be a si r1d0:c=0,v0 r1d100:c=0,!DB:Ok Cannot validate FlowField. The expression ''Y&X'' must be a si');
  end;

  [Test]
  procedure ExprThenLinkBlankExpr()
  begin
    Check(Two(19, 'X', ''), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,X) r1d0:c=5,v5 r1d100:c=5,v105(4,1,100,X)');
  end;

  [Test]
  procedure ExprThenLinkBothBlank()
  begin
    Check(Two(19, '', ''), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,) r1d0:c=0,v0 r1d100:c=0,v100(4,1,100,)');
  end;

  [Test]
  procedure ExprThenLinkOrFirst()
  begin
    Check(Two(19, 'X', 'X|Y'), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,X) r1d0:c=5,v5 r1d100:c=5,v105(4,1,100,X)');
  end;

  [Test]
  procedure ExprThenLinkOrSecond()
  begin
    Check(Two(19, 'Y', 'X|Y'), ' r0d0:c=0,v0 r0d100:c=0,v100(1,1,100,Y) r1d0:c=2,v2 r1d100:c=2,v102(4,1,100,Y)');
  end;

  local procedure Check(Log: Text; Expected: Text)
  begin
    Observer.Observe('r', Log);
    Observer.Expect('r', Expected);
    Observer.Verify();
  end;

  local procedure DateText(I: Integer): Text
  var D1: Text; D2: Text;
  begin
    D1 := Format(DMY2Date(15, 1, 2026));
    D2 := Format(DMY2Date(25, 1, 2026));
    case I of
      1: exit('>' + D1);
      2: exit('<>' + D1);
      3: exit(D1 + '|' + D2);
      4: exit(D1 + '..');
      5: exit('..' + D2);
      6: exit('<' + D1);
      7: exit('>=' + D1);
      8: exit('<=' + D2);
      9: exit(D2 + '|' + D1);
      10: exit('>' + D1 + '&<' + D2);
      11: exit(D1 + '..' + D2 + '|' + Format(DMY2Date(5, 2, 2026)));
      12: exit(D2 + '..' + D1);
    end;
  end;

  local procedure Upper(I: Integer): Text
  begin
    exit(Cell(10, DateText(I), '', '', false, 0) + Cell(10, DateText(I), '', '', false, 100) +
      Cell(10, DateText(I), '', '', true, 0) + Cell(10, DateText(I), '', '', true, 100));
  end;

  local procedure Two(FieldNo: Integer; A: Text; B: Text): Text
  begin
    exit(Cell(FieldNo, '', A, B, false, 0) + Cell(FieldNo, '', A, B, false, 100) +
      Cell(FieldNo, '', A, B, true, 0) + Cell(FieldNo, '', A, B, true, 100));
  end;

  // Delta 0 is the value equal to the current sum (0 where CalcFields raises).
  local procedure Cell(FieldNo: Integer; DateFilter: Text; T1: Text; T2: Text; Rows: Boolean; Delta: Decimal): Text
  var P: Record "SVO Up Parent"; S: Record "SVO Up Src"; Sum: Decimal; CalcText: Text; After: Text;
  begin
    asserterror begin
      Setup(P, FieldNo, DateFilter, T1, T2, Rows);
      Sum := Calc(P, FieldNo);
      Error('OK');
    end;
    if GetLastErrorText() = 'OK' then
      CalcText := Format(Sum, 0, 9)
    else begin
      CalcText := '!' + GetLastErrorCode();
      Sum := 0;
    end;
    ClearLastError();
    asserterror begin
      Setup(P, FieldNo, DateFilter, T1, T2, Rows);
      Val(P, FieldNo, Sum + Delta);
      After := 'v' + Format(Value(P, FieldNo), 0, 9);
      if Rows then
        S.SetFilter("Entry No.", '>3');
      if S.FindSet() then
        repeat
          if FieldNo >= 18 then
            After += StrSubstNo('(%1,%2,%3,%4)', S."Entry No.", S."Parent No.", Format(S.Amount, 0, 9), S.Kind)
          else
            After += StrSubstNo('(%1,%2,%3,%4,%5)', S."Entry No.", S."Parent No.", Format(S.Amount, 0, 9), S.Kind, Format(S."Posting Date", 0, '<Day,2><Month,2>'));
        until S.Next() = 0;
      Error('OK');
    end;
    if GetLastErrorText() <> 'OK' then begin
      After := '!' + GetLastErrorCode();
      if FieldNo >= 18 then
        After += ' ' + CopyStr(GetLastErrorText(), 1, 60);
    end;
    exit(StrSubstNo(' r%1d%2:c=%3,%4', Format(Rows, 0, 2), Delta, CalcText, After));
  end;

  local procedure Setup(var P: Record "SVO Up Parent"; FieldNo: Integer; DateFilter: Text; T1: Text; T2: Text; Rows: Boolean)
  var S: Record "SVO Up Src";
  begin
    S.DeleteAll();
    P.DeleteAll();
    Clear(P);
    P."No." := 1;
    P."Kind Text" := T1;
    if FieldNo >= 18 then
      P."Kind Expr" := T2
    else
      P."Kind Text 2" := T2;
    P.Insert();
    if DateFilter <> '' then
      P.SetFilter("Date Filter", DateFilter);
    if (T1 <> '') and (FieldNo < 18) then
      P.SetFilter("Kind Filter", T1);
    if Rows then begin
      Add(1, 1, 'X', DMY2Date(10, 1, 2026));
      Add(2, 2, 'Y', DMY2Date(20, 1, 2026));
      Add(3, 4, 'X', DMY2Date(30, 1, 2026));
    end;
  end;

  local procedure Add(N: Integer; A: Decimal; K: Code[10]; D: Date)
  var S: Record "SVO Up Src";
  begin
    S."Entry No." := N;
    S."Parent No." := 1;
    S.Amount := A;
    S.Kind := K;
    S."Posting Date" := D;
    S.Insert();
  end;

  local procedure Calc(var P: Record "SVO Up Parent"; FieldNo: Integer): Decimal
  begin
    case FieldNo of
      10: P.CalcFields(Upper);
      11: P.CalcFields(ConstField);
      12: P.CalcFields(FieldField);
      13: P.CalcFields(FilterField);
      14: P.CalcFields(ConstFilter);
      15: P.CalcFields(ConstConst);
      16: P.CalcFields(FlowConst);
      17: P.CalcFields(FilterFilter);
      18: P.CalcFields(LinkThenExpr);
      19: P.CalcFields(ExprThenLink);
    end;
    exit(Value(P, FieldNo));
  end;

  local procedure Value(var P: Record "SVO Up Parent"; FieldNo: Integer): Decimal
  begin
    case FieldNo of
      10: exit(P.Upper);
      11: exit(P.ConstField);
      12: exit(P.FieldField);
      13: exit(P.FilterField);
      14: exit(P.ConstFilter);
      15: exit(P.ConstConst);
      16: exit(P.FlowConst);
      17: exit(P.FilterFilter);
      18: exit(P.LinkThenExpr);
      19: exit(P.ExprThenLink);
    end;
  end;

  local procedure Val(var P: Record "SVO Up Parent"; FieldNo: Integer; V: Decimal)
  begin
    case FieldNo of
      10: P.Validate(Upper, V);
      11: P.Validate(ConstField, V);
      12: P.Validate(FieldField, V);
      13: P.Validate(FilterField, V);
      14: P.Validate(ConstFilter, V);
      15: P.Validate(ConstConst, V);
      16: P.Validate(FlowConst, V);
      17: P.Validate(FilterFilter, V);
      18: P.Validate(LinkThenExpr, V);
      19: P.Validate(ExprThenLink, V);
    end;
  end;
}
