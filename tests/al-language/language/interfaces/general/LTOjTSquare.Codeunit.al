// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-interfaces-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), interfaces and codeunits of this file, self-contained test codeunit 71051
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Interface variables: implementing codeunits, assignment, shared instance, uninitialized call, default implementation via enum
// BC versions: 29 (27 and 28 by CI)

interface "LT OjT IShape"
{
    procedure GetArea(): Integer;
    procedure ShapeName(): Text;
    procedure Grow(By: Integer);
    procedure Describe(var Info: Text): Boolean;
}

codeunit 71047 "LT OjT Square" implements "LT OjT IShape"
{
    var
        Side: Integer;

    procedure Init(NewSide: Integer)
    begin
        Side := NewSide;
    end;

    procedure GetArea(): Integer
    begin
        exit(Side * Side);
    end;

    procedure ShapeName(): Text
    begin
        exit('Square');
    end;

    procedure Grow(By: Integer)
    begin
        Side += By;
    end;

    procedure Describe(var Info: Text): Boolean
    begin
        Info := 'side=' + Format(Side);
        exit(Side > 0);
    end;
}

codeunit 71048 "LT OjT Rect" implements "LT OjT IShape"
{
    var
        W: Integer;
        H: Integer;

    procedure Init(NewW: Integer; NewH: Integer)
    begin
        W := NewW;
        H := NewH;
    end;

    procedure GetArea(): Integer
    begin
        exit(W * H);
    end;

    procedure ShapeName(): Text
    begin
        exit('Rect');
    end;

    procedure Grow(By: Integer)
    begin
        W += By;
        H += By;
    end;

    procedure Describe(var Info: Text): Boolean
    begin
        Info := 'w=' + Format(W) + ',h=' + Format(H);
        exit(true);
    end;
}

codeunit 71049 "LT OjT Shape Plain" implements "LT OjT IShape"
{
    procedure GetArea(): Integer
    begin
        exit(-1);
    end;

    procedure ShapeName(): Text
    begin
        exit('Plain');
    end;

    procedure Grow(By: Integer)
    begin
    end;

    procedure Describe(var Info: Text): Boolean
    begin
        Info := 'plain';
        exit(false);
    end;
}

enum 71050 "LT OjT Shape" implements "LT OjT IShape"
{
    Extensible = false;
    DefaultImplementation = "LT OjT IShape" = "LT OjT Shape Plain";

    value(0; Plain) { }
    value(1; Square) { Implementation = "LT OjT IShape" = "LT OjT Square"; }
    value(2; Rect) { Implementation = "LT OjT IShape" = "LT OjT Rect"; }
}

codeunit 71051 "LT OjT Interface Basics"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Assign_FromCodeunitVariable()
    var
        Observer: Codeunit "Probe Observer";
        Sq: Codeunit "LT OjT Square";
        Shape: Interface "LT OjT IShape";
        Info: Text;
        Ok: Boolean;
    begin
        Sq.Init(3);
        Shape := Sq;
        Observer.Observe('area', Format(Shape.GetArea()));
        Observer.Observe('name', Shape.ShapeName());
        Shape.Grow(2);
        Observer.Observe('areaAfterGrow', Format(Shape.GetArea()));
        Observer.Observe('codeunitSeesGrow', Format(Sq.GetArea()));
        Ok := Shape.Describe(Info);
        Observer.Observe('describe', Format(Ok) + '|' + Info);
        Observer.Expect('area', '9');
        Observer.Expect('name', 'Square');
        Observer.Expect('areaAfterGrow', '25');
        Observer.Expect('codeunitSeesGrow', '25');
        Observer.Expect('describe', 'Yes|side=5');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_SharedInstance()
    var
        Observer: Codeunit "Probe Observer";
        Sq: Codeunit "LT OjT Square";
        S1: Interface "LT OjT IShape";
        S2: Interface "LT OjT IShape";
    begin
        Sq.Init(1);
        S1 := Sq;
        S2 := S1;
        S1.Grow(4);
        Observer.Observe('s1', Format(S1.GetArea()));
        Observer.Observe('s2', Format(S2.GetArea()));
        Observer.Observe('sq', Format(Sq.GetArea()));
        Sq.Grow(1);
        Observer.Observe('s1AfterCodeunitGrow', Format(S1.GetArea()));
        Observer.Expect('s1', '25');
        Observer.Expect('s2', '25');
        Observer.Expect('sq', '25');
        Observer.Expect('s1AfterCodeunitGrow', '36');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Reassign()
    var
        Observer: Codeunit "Probe Observer";
        Sq: Codeunit "LT OjT Square";
        Rc: Codeunit "LT OjT Rect";
        Shape: Interface "LT OjT IShape";
    begin
        Sq.Init(2);
        Rc.Init(2, 5);
        Shape := Sq;
        Observer.Observe('first', Shape.ShapeName() + ':' + Format(Shape.GetArea()));
        Shape := Rc;
        Observer.Observe('second', Shape.ShapeName() + ':' + Format(Shape.GetArea()));
        Shape.Grow(1);
        Observer.Observe('grown', Format(Shape.GetArea()));
        Observer.Observe('squareUnchanged', Format(Sq.GetArea()));
        Observer.Expect('first', 'Square:4');
        Observer.Expect('second', 'Rect:10');
        Observer.Expect('grown', '18');
        Observer.Expect('squareUnchanged', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Uninitialized_Call()
    var
        Observer: Codeunit "Probe Observer";
        Shape: Interface "LT OjT IShape";
        N: Integer;
        T: Text;
    begin
        asserterror N := Shape.GetArea();
        Observer.ObserveError('area');
        asserterror T := Shape.ShapeName();
        Observer.ObserveError('name');
        asserterror Shape.Grow(1);
        Observer.ObserveError('grow');
        Observer.Expect('area|text', 'Interface not initialized');
        Observer.Expect('area|code', 'InvalidOperation');
        Observer.Expect('name|text', 'Interface not initialized');
        Observer.Expect('name|code', 'InvalidOperation');
        Observer.Expect('grow|text', 'Interface not initialized');
        Observer.Expect('grow|code', 'InvalidOperation');
        Observer.Verify();
    end;

    [Test]
    procedure Uninitialized_AfterClear()
    var
        Observer: Codeunit "Probe Observer";
        Sq: Codeunit "LT OjT Square";
        Shape: Interface "LT OjT IShape";
        N: Integer;
    begin
        Sq.Init(2);
        Shape := Sq;
        Observer.Observe('before', Format(Shape.GetArea()));
        Clear(Shape);
        asserterror N := Shape.GetArea();
        Observer.ObserveError('afterClear');
        Observer.Expect('before', '4');
        Observer.Expect('afterClear|text', 'Interface not initialized');
        Observer.Expect('afterClear|code', 'InvalidOperation');
        Observer.Verify();
    end;

    [Test]
    procedure Uninitialized_AssignedFromUninitialized()
    var
        Observer: Codeunit "Probe Observer";
        A: Interface "LT OjT IShape";
        B: Interface "LT OjT IShape";
        N: Integer;
    begin
        asserterror B := A;
        Observer.ObserveError('af224');
        asserterror N := B.GetArea();
        Observer.ObserveError('copyOfEmpty');
        Observer.Expect('af224|text', 'Interface not initialized');
        Observer.Expect('af224|code', 'InvalidOperation');
        Observer.Expect('copyOfEmpty|text', 'Interface not initialized');
        Observer.Expect('copyOfEmpty|code', 'InvalidOperation');
        Observer.Verify();
    end;

    [Test]
    procedure Enum_ImplementationSelection()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Enum "LT OjT Shape";
        Shape: Interface "LT OjT IShape";
        Info: Text;
        Ok: Boolean;
    begin
        Kind := Kind::Square;
        Shape := Kind;
        Observer.Observe('square.name', Shape.ShapeName());
        Observer.Observe('square.area', Format(Shape.GetArea()));
        Kind := Kind::Rect;
        Shape := Kind;
        Observer.Observe('rect.name', Shape.ShapeName());
        Observer.Observe('rect.area', Format(Shape.GetArea()));
        Kind := Kind::Plain;
        Shape := Kind;
        Observer.Observe('plain.name', Shape.ShapeName());
        Ok := Shape.Describe(Info);
        Observer.Observe('plain.describe', Format(Ok) + '|' + Info);
        Observer.Expect('square.name', 'Square');
        Observer.Expect('square.area', '0');
        Observer.Expect('rect.name', 'Rect');
        Observer.Expect('rect.area', '0');
        Observer.Expect('plain.name', 'Plain');
        Observer.Expect('plain.describe', 'No|plain');
        Observer.Verify();
    end;

    [Test]
    procedure Enum_ImplementationIsFreshInstance()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Enum "LT OjT Shape";
        S1: Interface "LT OjT IShape";
        S2: Interface "LT OjT IShape";
    begin
        Kind := Kind::Square;
        S1 := Kind;
        S1.Grow(3);
        S2 := Kind;
        Observer.Observe('s1', Format(S1.GetArea()));
        Observer.Observe('s2', Format(S2.GetArea()));
        S2.Grow(2);
        Observer.Observe('s1again', Format(S1.GetArea()));
        Observer.Observe('s2again', Format(S2.GetArea()));
        Observer.Expect('s1', '9');
        Observer.Expect('s2', '0');
        Observer.Expect('s1again', '9');
        Observer.Expect('s2again', '4');
        Observer.Verify();
    end;

    [Test]
    procedure VarParameter_ThroughInterface()
    var
        Observer: Codeunit "Probe Observer";
        Rc: Codeunit "LT OjT Rect";
        Shape: Interface "LT OjT IShape";
        Info: Text;
    begin
        Rc.Init(4, 6);
        Shape := Rc;
        Info := 'unchanged';
        Observer.Observe('result', Format(Shape.Describe(Info)));
        Observer.Observe('info', Info);
        Observer.Expect('result', 'Yes');
        Observer.Expect('info', 'w=4,h=6');
        Observer.Verify();
    end;

    [Test]
    procedure PassInterface_ToProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Sq: Codeunit "LT OjT Square";
        Shape: Interface "LT OjT IShape";
    begin
        Sq.Init(2);
        Observer.Observe('byValue', Format(AreaOf(Sq)));
        Observer.Observe('grew', Format(Sq.GetArea()));
        Shape := Sq;
        Observer.Observe('viaVar', Format(GrowAndArea(Shape)));
        Observer.Expect('byValue', '9');
        Observer.Expect('grew', '9');
        Observer.Expect('viaVar', '169');
        Observer.Verify();
    end;

    local procedure AreaOf(Shape: Interface "LT OjT IShape"): Integer
    begin
        Shape.Grow(1);
        exit(Shape.GetArea());
    end;

    local procedure GrowAndArea(var Shape: Interface "LT OjT IShape"): Integer
    begin
        Shape.Grow(10);
        exit(Shape.GetArea());
    end;

    [Test]
    procedure Interface_Format_AssignedCodeunit_GivesImplementingCodeunitId()
    // CLAIM: Format of an interface variable that holds a codeunit gives that codeunit's object ID, with no standard format and with standard format 9.
    var
        Observer: Codeunit "Probe Observer";
        Sq: Codeunit "LT OjT Square";
        Sq2: Codeunit "LT OjT Square";
        Rc: Codeunit "LT OjT Rect";
        SquareShape: Interface "LT OjT IShape";
        OtherSquareShape: Interface "LT OjT IShape";
        RectShape: Interface "LT OjT IShape";
    begin
        Sq2.Init(7);
        SquareShape := Sq;
        OtherSquareShape := Sq2;
        RectShape := Rc;
        Observer.Observe('square', Format(SquareShape));
        Observer.Observe('otherSquare', Format(OtherSquareShape));
        Observer.Observe('rect', Format(RectShape));
        Observer.Observe('square9', Format(SquareShape, 0, 9));
        Observer.Expect('square', '71047');
        Observer.Expect('otherSquare', '71047');
        Observer.Expect('rect', '71048');
        Observer.Expect('square9', '71047');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_Format_WithLength_CutsAt3PadsAt10NotAtMinus60()
    // CLAIM: a Format length of 3 cuts the codeunit ID of an interface to its first 3 characters, a length of 10 adds trailing blanks up to 10 characters, a length of -60 adds none.
    var
        Observer: Codeunit "Probe Observer";
        Sq: Codeunit "LT OjT Square";
        Shape: Interface "LT OjT IShape";
    begin
        Shape := Sq;
        Observer.Observe('len3', Format(Shape, 3));
        Observer.Observe('lenMinus60', Format(Shape, -60));
        Observer.Observe('lenMinus60.length', Format(StrLen(Format(Shape, -60))));
        Observer.Observe('len10', '[' + Format(Shape, 10) + ']');
        Observer.Expect('len3', '710');
        Observer.Expect('lenMinus60', '71047');
        Observer.Expect('lenMinus60.length', '5');
        Observer.Expect('len10', '[71047     ]');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_Format_FromEnumAndReturnValue_GivesImplementingCodeunitId()
    // CLAIM: an interface taken from an enum value or returned by a procedure formats as the ID of the codeunit that implements it.
    var
        Observer: Codeunit "Probe Observer";
        Kind: Enum "LT OjT Shape";
        Shape: Interface "LT OjT IShape";
    begin
        Shape := Kind::Rect;
        Observer.Observe('enumRect', Format(Shape));
        Shape := Kind::Plain;
        Observer.Observe('enumDefault', Format(Shape));
        Observer.Observe('returned', Format(SquareShapeOf()));
        Observer.Expect('enumRect', '71048');
        Observer.Expect('enumDefault', '71049');
        Observer.Expect('returned', '71047');
        Observer.Verify();
    end;

    [Test]
    procedure Codeunit_Format_Variable_GivesCodeunitId()
    // CLAIM: Format of a codeunit variable gives the codeunit's object ID.
    var
        Observer: Codeunit "Probe Observer";
        Sq: Codeunit "LT OjT Square";
        Rc: Codeunit "LT OjT Rect";
    begin
        Observer.Observe('square', Format(Sq));
        Observer.Observe('rect', Format(Rc));
        Observer.Expect('square', '71047');
        Observer.Expect('rect', '71048');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_ToVariant_Assigned_IsCodeunitAndFormatsAsId()
    // CLAIM: a Variant assigned from an interface variable holds a codeunit (IsCodeunit) and formats as its object ID.
    var
        Observer: Codeunit "Probe Observer";
        Rc: Codeunit "LT OjT Rect";
        Shape: Interface "LT OjT IShape";
        Value: Variant;
    begin
        Shape := Rc;
        Value := Shape;
        Observer.Observe('isCodeunit', Format(Value.IsCodeunit(), 0, 9));
        Observer.Observe('format', Format(Value));
        Observer.Expect('isCodeunit', 'true');
        Observer.Expect('format', '71048');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_Format_Unassigned_ThrowsInterfaceNotInitialized()
    // CLAIM: Format and StrSubstNo of an interface variable that was never assigned, and Format of one that was cleared, raise "Interface not initialized".
    var
        Observer: Codeunit "Probe Observer";
        Sq: Codeunit "LT OjT Square";
        Unassigned: Interface "LT OjT IShape";
        Cleared: Interface "LT OjT IShape";
        T: Text;
    begin
        Cleared := Sq;
        Observer.Observe('beforeClear', Format(Cleared));
        Clear(Cleared);
        asserterror T := Format(Unassigned);
        Observer.ObserveError('format');
        asserterror T := Format(Unassigned, 0, 9);
        Observer.ObserveError('format9');
        asserterror T := StrSubstNo('%1', Unassigned);
        Observer.ObserveError('strSubstNo');
        asserterror T := Format(Cleared);
        Observer.ObserveError('cleared');
        Observer.Expect('beforeClear', '71047');
        Observer.Expect('format|text', 'Interface not initialized');
        Observer.Expect('format|code', 'InvalidOperation');
        Observer.Expect('format9|text', 'Interface not initialized');
        Observer.Expect('format9|code', 'InvalidOperation');
        Observer.Expect('strSubstNo|text', 'Interface not initialized');
        Observer.Expect('strSubstNo|code', 'InvalidOperation');
        Observer.Expect('cleared|text', 'Interface not initialized');
        Observer.Expect('cleared|code', 'InvalidOperation');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_ToVariant_Unassigned_ThrowsInterfaceNotInitialized()
    // CLAIM: assigning an unassigned interface variable to a Variant raises "Interface not initialized" and leaves the Variant without its earlier Integer value.
    var
        Observer: Codeunit "Probe Observer";
        Shape: Interface "LT OjT IShape";
        Value: Variant;
    begin
        Value := 42;
        Observer.Observe('before', Format(Value));
        asserterror Value := Shape;
        Observer.ObserveError('assign');
        Observer.Observe('value', Format(Value));
        Observer.Observe('isInteger', Format(Value.IsInteger(), 0, 9));
        Observer.Observe('isCodeunit', Format(Value.IsCodeunit(), 0, 9));
        Observer.Expect('before', '42');
        Observer.Expect('assign|text', 'Interface not initialized');
        Observer.Expect('assign|code', 'InvalidOperation');
        Observer.Expect('value', '');
        Observer.Expect('isInteger', 'false');
        Observer.Expect('isCodeunit', 'false');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_PassAsArgument_Unassigned_ThrowsInterfaceNotInitialized()
    // CLAIM: passing an unassigned interface variable to a by-value parameter raises "Interface not initialized", although the procedure never uses it (ArrayInterfaceElements.ValueElement has an array element handed to a procedure that uses it).
    var
        Observer: Codeunit "Probe Observer";
        Sq: Codeunit "LT OjT Square";
        Assigned: Interface "LT OjT IShape";
        Unassigned: Interface "LT OjT IShape";
        Ran: Boolean;
    begin
        Assigned := Sq;
        NoteShape(Assigned, Ran);
        Observer.Observe('assigned.ran', Format(Ran, 0, 9));
        Ran := false;
        asserterror NoteShape(Unassigned, Ran);
        Observer.ObserveError('unassigned');
        Observer.Observe('unassigned.ran', Format(Ran, 0, 9));
        Observer.Expect('assigned.ran', 'true');
        Observer.Expect('unassigned|text', 'Interface not initialized');
        Observer.Expect('unassigned|code', 'InvalidOperation');
        Observer.Expect('unassigned.ran', 'false');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_PassAsVarArgument_Unassigned_RunsTheProcedure()
    // CLAIM: passing an unassigned interface variable to a var parameter raises nothing: a procedure that does not use it runs, unlike with the by-value parameter above.
    var
        Observer: Codeunit "Probe Observer";
        Unassigned: Interface "LT OjT IShape";
        Ran: Boolean;
    begin
        NoteShapeByVar(Unassigned, Ran);
        Observer.Observe('ran', Format(Ran, 0, 9));
        Observer.Expect('ran', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_ListAdd_Unassigned_ThrowsInterfaceNotInitialized()
    // CLAIM: adding an unassigned interface variable to a List raises "Interface not initialized" and adds no element.
    var
        Observer: Codeunit "Probe Observer";
        Sq: Codeunit "LT OjT Square";
        Assigned: Interface "LT OjT IShape";
        Unassigned: Interface "LT OjT IShape";
        Shapes: List of [Interface "LT OjT IShape"];
    begin
        Assigned := Sq;
        Shapes.Add(Assigned);
        asserterror Shapes.Add(Unassigned);
        Observer.ObserveError('add');
        Observer.Observe('count', Format(Shapes.Count()));
        Observer.Expect('add|text', 'Interface not initialized');
        Observer.Expect('add|code', 'InvalidOperation');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_Return_Unassigned_ThrowsInterfaceNotInitialized()
    // CLAIM: taking the result of a procedure with an interface return type that assigns no value raises "Interface not initialized".
    var
        Observer: Codeunit "Probe Observer";
        Shape: Interface "LT OjT IShape";
        T: Text;
    begin
        asserterror Shape := NoShape();
        Observer.ObserveError('assign');
        asserterror T := Format(NoShape());
        Observer.ObserveError('format');
        Observer.Expect('assign|text', 'Interface not initialized');
        Observer.Expect('assign|code', 'InvalidOperation');
        Observer.Expect('format|text', 'Interface not initialized');
        Observer.Expect('format|code', 'InvalidOperation');
        Observer.Verify();
    end;

    [Test]
    procedure List_Format_OfInterfaces_GivesEmptyText()
    // CLAIM: Format of a List of interfaces gives the empty text, while its element formats as the codeunit ID.
    var
        Observer: Codeunit "Probe Observer";
        Sq: Codeunit "LT OjT Square";
        Shape: Interface "LT OjT IShape";
        Shapes: List of [Interface "LT OjT IShape"];
    begin
        Shape := Sq;
        Shapes.Add(Shape);
        Observer.Observe('element', Format(Shapes.Get(1)));
        Observer.Observe('list', Format(Shapes));
        Observer.Expect('element', '71047');
        Observer.Expect('list', '');
        Observer.Verify();
    end;

    local procedure SquareShapeOf(): Interface "LT OjT IShape"
    var
        Sq: Codeunit "LT OjT Square";
    begin
        exit(Sq);
    end;

    local procedure NoShape(): Interface "LT OjT IShape"
    begin
    end;

    local procedure NoteShape(Shape: Interface "LT OjT IShape"; var Ran: Boolean)
    begin
        Ran := true;
    end;

    local procedure NoteShapeByVar(var Shape: Interface "LT OjT IShape"; var Ran: Boolean)
    begin
        Ran := true;
    end;
}
