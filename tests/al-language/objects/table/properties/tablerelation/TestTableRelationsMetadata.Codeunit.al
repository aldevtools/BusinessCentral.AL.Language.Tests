// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Fixtures used: ALT Relation Child (60029), ALT Relation Parent (60028), ALT Relation Parent B (60030);
//                Base Application "Sales Line" (37) and Item (27)
// BC versions: every version in the CI matrix; nothing here is version-guarded
//
// Pins the built-in "Table Relations Metadata" system virtual table (2000000141): one row per
// (table, field, relation, condition) computed from each field's TableRelation property. Base
// Application reads it to find the table and field a lookup should open -- "Config. Template
// Management".GetLookupParameters starts with
//
//     TableRelationsMetadata.SetRange("Table ID", ...); SetRange("Field No.", ...);
//     if TableRelationsMetadata.IsEmpty() then exit;
//
// so a table that answers no rows makes that code return without opening anything, silently.
//
// IsEmpty, Count and FindSet are asserted separately on purpose: they reach a data provider by
// different paths, and one answering correctly says nothing about the others.
//
// Negative cases carry as much weight as the positive ones: a provider that answered the same
// rows for every field would pass the positive tests alone, so a field with no TableRelation
// (ALT Relation Child."Soft Ref") must answer no rows.
//
// The last test reads a Base Application table, so the rows come from a precompiled app's
// metadata rather than from this app's source.

codeunit 60982 "Test Table Relations Metadata"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Record_TableRelationsMetadata_PlainRelation_YieldsOneRowNamingTheRelatedTable()
    // CLAIM: a field with an unconditional TableRelation has exactly one row, naming the
    // related table and its primary-key field.
    var
        Relations: Record "Table Relations Metadata";
        Child: Record "ALT Relation Child";
    begin
        Initialize();

        Relations.SetRange("Table ID", Database::"ALT Relation Child");
        Relations.SetRange("Field No.", Child.FieldNo("Validated Ref"));

        Assert.IsFalse(Relations.IsEmpty(), 'IsEmpty: a field declaring a TableRelation must have a Table Relations Metadata row');
        Assert.AreEqual(1, Relations.Count(), 'Count: an unconditional TableRelation is one row');
        Assert.IsTrue(Relations.FindFirst(), 'FindFirst: the row must be readable');
        Assert.AreEqual(Database::"ALT Relation Parent", Relations."Related Table ID", 'Related Table ID');
        Assert.AreEqual(1, Relations."Related Field No.", 'Related Field No. -- ALT Relation Parent.Code is field 1');
        Assert.AreEqual(1, Relations."Relation No.", 'Relation No.');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_FieldWithoutRelation_YieldsNoRows()
    // CLAIM: a field that declares no TableRelation has no rows, by IsEmpty, Count and Find.
    var
        Relations: Record "Table Relations Metadata";
        Child: Record "ALT Relation Child";
    begin
        Initialize();

        Relations.SetRange("Table ID", Database::"ALT Relation Child");
        Relations.SetRange("Field No.", Child.FieldNo("Soft Ref"));

        Assert.IsTrue(Relations.IsEmpty(), 'IsEmpty: "Soft Ref" declares no TableRelation');
        Assert.AreEqual(0, Relations.Count(), 'Count: "Soft Ref" declares no TableRelation');
        Assert.IsFalse(Relations.FindFirst(), 'FindFirst: "Soft Ref" declares no TableRelation');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_IfElseRelation_YieldsOneRowPerBranchInOrder()
    // CLAIM: `if (Kind = const(A)) Parent else Parent B` is two relations, numbered in
    // declaration order, each naming its own related table.
    var
        Relations: Record "Table Relations Metadata";
        Child: Record "ALT Relation Child";
    begin
        Initialize();

        Relations.SetRange("Table ID", Database::"ALT Relation Child");
        Relations.SetRange("Field No.", Child.FieldNo("Conditional Ref"));

        Assert.AreEqual(2, Relations.Count(), 'Count: an if/else TableRelation is two relations');
        Assert.IsTrue(Relations.FindSet(), 'FindSet: the rows must be readable');
        Assert.AreEqual(1, Relations."Relation No.", 'first row Relation No.');
        Assert.AreEqual(Database::"ALT Relation Parent", Relations."Related Table ID", 'first row names the if-branch table');
        Assert.AreEqual(Child.FieldNo(Kind), Relations."Condition Field No.", 'first row is conditioned on Kind');
        Assert.AreEqual(1, Relations.Next(), 'a second row must follow');
        Assert.AreEqual(2, Relations."Relation No.", 'second row Relation No.');
        Assert.AreEqual(Database::"ALT Relation Parent B", Relations."Related Table ID", 'second row names the else-branch table');
        Assert.AreEqual(0, Relations.Next(), 'no third row');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_RelatedTableFilter_SelectsTheMatchingBranch()
    // CLAIM: filtering on "Related Table ID" as well selects only the relation to that table --
    // the second step GetLookupParameters takes.
    var
        Relations: Record "Table Relations Metadata";
        Child: Record "ALT Relation Child";
    begin
        Initialize();

        Relations.SetRange("Table ID", Database::"ALT Relation Child");
        Relations.SetRange("Field No.", Child.FieldNo("Conditional Ref"));
        Relations.SetRange("Related Table ID", Database::"ALT Relation Parent B");

        Assert.AreEqual(1, Relations.Count(), 'Count: exactly one branch relates to ALT Relation Parent B');
        Assert.IsTrue(Relations.FindFirst(), 'FindFirst');
        Assert.AreEqual(2, Relations."Relation No.", 'the else branch is relation 2');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_BaseApplicationTable_YieldsItsConditionalRelations()
    // CLAIM: a Base Application table's relations are served too. Sales Line."No." relates to
    // Item when Type = Item, so a row with Related Table ID = Item exists, is conditioned on
    // Type, and names Item's primary-key field.
    var
        Relations: Record "Table Relations Metadata";
        SalesLine: Record "Sales Line";
        Item: Record Item;
    begin
        Initialize();

        Relations.SetRange("Table ID", Database::"Sales Line");
        Relations.SetRange("Field No.", SalesLine.FieldNo("No."));
        Assert.IsFalse(Relations.IsEmpty(), 'IsEmpty: Sales Line."No." declares a TableRelation');
        Assert.IsTrue(Relations.Count() > 1, 'Count: Sales Line."No." relates to a different table per Type');

        Relations.SetRange("Related Table ID", Database::Item);
        Assert.IsTrue(Relations.FindFirst(), 'a relation from Sales Line."No." to Item must exist');
        Assert.AreEqual(Item.FieldNo("No."), Relations."Related Field No.", 'Related Field No. is Item."No."');
        Assert.AreEqual(SalesLine.FieldNo(Type), Relations."Condition Field No.", 'the Item relation is conditioned on Type');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_TableIdRange_YieldsEveryRelationOfTheTablesInIt()
    // CLAIM: a range filter on "Table ID" yields the rows of every table in the range. Of
    // 60028..60030 only ALT Relation Child declares relations: "Validated Ref", "Unvalidated Ref",
    // two for "Conditional Ref", "Single Cond Ref" and "Filtered Ref" -- six rows. A where() filter
    // on the related table is not a condition row. The field filter leaves out the system fields
    // (numbered from 2000000000), whose own relations are not what this test is about.
    var
        Relations: Record "Table Relations Metadata";
    begin
        Initialize();

        Relations.SetRange("Table ID", Database::"ALT Relation Parent", Database::"ALT Relation Parent B");
        Relations.SetRange("Field No.", 1, 1999999999);

        Assert.AreEqual(6, Relations.Count(), 'Count: six relation rows across 60028..60030, all on ALT Relation Child');
        Assert.IsTrue(Relations.FindFirst(), 'FindFirst');
        Assert.AreEqual(Database::"ALT Relation Child", Relations."Table ID", 'the first row belongs to the only table in the range with relations');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_TableIdRange_ReadsInKeyOrderBothWays()
    // CLAIM: rows come back in primary-key order, and Ascending(false) reverses it at the
    // Table ID level. "Sales Header" (36) and "Sales Line" (37) both declare relations, so an
    // ascending FindFirst over 36..37 starts on 36 and a descending one starts on 37.
    var
        Relations: Record "Table Relations Metadata";
    begin
        Initialize();

        Relations.SetRange("Table ID", Database::"Sales Header", Database::"Sales Line");

        Assert.IsTrue(Relations.FindFirst(), 'ascending FindFirst');
        Assert.AreEqual(Database::"Sales Header", Relations."Table ID", 'ascending starts at the lowest table id with relations');

        Relations.Ascending(false);
        Assert.IsTrue(Relations.FindFirst(), 'descending FindFirst');
        Assert.AreEqual(Database::"Sales Line", Relations."Table ID", 'descending starts at the highest table id with relations');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_IntegerConst_ListsTheValue()
    // CLAIM: a const() condition on a Integer field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // const(5)
        AssertCondition(100, 'CONST', 2, '5');
        // const(0)
        AssertCondition(101, 'CONST', 2, '0');
        // const(-5)
        AssertCondition(102, 'CONST', 2, '-5');
        // const(007)
        AssertCondition(103, 'CONST', 2, '7');
        // const(2000000000)
        AssertCondition(104, 'CONST', 2, '2000000000');
        // const( - 5 )
        AssertCondition(105, 'CONST', 2, '-5');
        // const(-0)
        AssertCondition(106, 'CONST', 2, '0');
        // const( 5 )
        AssertCondition(107, 'CONST', 2, '5');
        // const(-007)
        AssertCondition(108, 'CONST', 2, '-7');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_IntegerFilter_ListsTheValue()
    // CLAIM: a filter() condition on a Integer field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // filter(1|2)
        AssertCondition(109, 'FILTER', 2, '1|2');
        // filter(1 | 2)
        AssertCondition(110, 'FILTER', 2, '1|2');
        // filter(<>0)
        AssertCondition(111, 'FILTER', 2, '<>0');
        // filter(<> 0)
        AssertCondition(112, 'FILTER', 2, '<>0');
        // filter(1 .. 3)
        AssertCondition(113, 'FILTER', 2, '1..3');
        // filter(> 1 & < 5)
        AssertCondition(114, 'FILTER', 2, '>1&<5');
        // filter(>= 1)
        AssertCondition(115, 'FILTER', 2, '>=1');
        // filter(<= 3)
        AssertCondition(116, 'FILTER', 2, '<=3');
        // filter(.. 5)
        AssertCondition(117, 'FILTER', 2, '..5');
        // filter(5 ..)
        AssertCondition(118, 'FILTER', 2, '5..');
        // filter(-5)
        AssertCondition(119, 'FILTER', 2, '-5');
        // filter(-5 .. -1)
        AssertCondition(120, 'FILTER', 2, '-5..-1');
        // filter(007)
        AssertCondition(121, 'FILTER', 2, '7');
        // filter('5')
        AssertCondition(122, 'FILTER', 2, '5');
        // filter(5)
        AssertCondition(123, 'FILTER', 2, '5');
        // filter( 7 )
        AssertCondition(124, 'FILTER', 2, '7');
        // filter(1..3|5)
        AssertCondition(125, 'FILTER', 2, '1..3|5');
        // filter(> 1 & <> 3)
        AssertCondition(126, 'FILTER', 2, '>1&<>3');
        // filter(- 5)
        AssertCondition(127, 'FILTER', 2, '-5');
        // filter(007 .. 010)
        AssertCondition(128, 'FILTER', 2, '7..10');
        // filter(<>007)
        AssertCondition(129, 'FILTER', 2, '<>7');
        // filter(1|2|3|4|5|6|7|8|9|10|11|12|13|14|15)
        AssertCondition(130, 'FILTER', 2, '1|2|3|4|5|6|7|8|9|10|11|12|13|');
        // filter('1|2')
        AssertCondition(131, 'FILTER', 2, '1|2');
        // filter('> 1')
        AssertCondition(132, 'FILTER', 2, '> 1');
        // filter('007')
        AssertCondition(133, 'FILTER', 2, '007');
        // filter(<1)
        AssertCondition(134, 'FILTER', 2, '<1');
        // filter(>1)
        AssertCondition(135, 'FILTER', 2, '>1');
        // filter(<=1)
        AssertCondition(136, 'FILTER', 2, '<=1');
        // filter(>=1)
        AssertCondition(137, 'FILTER', 2, '>=1');
        // filter(<>1)
        AssertCondition(138, 'FILTER', 2, '<>1');
        // filter(=1)
        AssertCondition(139, 'FILTER', 2, '=1');
        // filter(1|9)
        AssertCondition(140, 'FILTER', 2, '1|9');
        // filter(<>1&<>9)
        AssertCondition(141, 'FILTER', 2, '<>1&<>9');
        // filter(1..9)
        AssertCondition(142, 'FILTER', 2, '1..9');
        // filter(..9)
        AssertCondition(143, 'FILTER', 2, '..9');
        // filter(1..)
        AssertCondition(144, 'FILTER', 2, '1..');
        // filter((1))
        AssertCondition(145, 'FILTER', 2, '(1)');
        // filter(1|<new line> 2)
        AssertCondition(146, 'FILTER', 2, '1|2');
        // filter(1 /*c*/ |2)
        AssertCondition(147, 'FILTER', 2, '1|2');
        // filter(>1|<>2&<3)
        AssertCondition(148, 'FILTER', 2, '>1|<>2&<3');
        // filter(-007)
        AssertCondition(149, 'FILTER', 2, '-7');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_BigIntegerConst_ListsTheValue()
    // CLAIM: a const() condition on a BigInteger field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // const(5)
        AssertCondition(150, 'CONST', 3, '5');
        // const(-5)
        AssertCondition(151, 'CONST', 3, '-5');
        // const(007)
        AssertCondition(152, 'CONST', 3, '7');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_BigIntegerFilter_ListsTheValue()
    // CLAIM: a filter() condition on a BigInteger field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // filter(> 5)
        AssertCondition(153, 'FILTER', 3, '>5');
        // filter(007)
        AssertCondition(154, 'FILTER', 3, '7');
        // filter(<1)
        AssertCondition(155, 'FILTER', 3, '<1');
        // filter(>1)
        AssertCondition(156, 'FILTER', 3, '>1');
        // filter(<=1)
        AssertCondition(157, 'FILTER', 3, '<=1');
        // filter(>=1)
        AssertCondition(158, 'FILTER', 3, '>=1');
        // filter(<>1)
        AssertCondition(159, 'FILTER', 3, '<>1');
        // filter(=1)
        AssertCondition(160, 'FILTER', 3, '=1');
        // filter(1|9)
        AssertCondition(161, 'FILTER', 3, '1|9');
        // filter(<>1&<>9)
        AssertCondition(162, 'FILTER', 3, '<>1&<>9');
        // filter(1..9)
        AssertCondition(163, 'FILTER', 3, '1..9');
        // filter(..9)
        AssertCondition(164, 'FILTER', 3, '..9');
        // filter(1..)
        AssertCondition(165, 'FILTER', 3, '1..');
        // filter((1))
        AssertCondition(166, 'FILTER', 3, '(1)');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_DecimalConst_ListsTheValue()
    // CLAIM: a const() condition on a Decimal field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // const(1.5)
        AssertCondition(167, 'CONST', 4, '1.5');
        // const(1.50)
        AssertCondition(168, 'CONST', 4, '1.50');
        // const(2)
        AssertCondition(169, 'CONST', 4, '2');
        // const(-1.5)
        AssertCondition(170, 'CONST', 4, '-1.5');
        // const(0)
        AssertCondition(171, 'CONST', 4, '0');
        // const(0.0)
        AssertCondition(172, 'CONST', 4, '0.0');
        // const(1000000.5)
        AssertCondition(173, 'CONST', 4, '1000000.5');
        // const(007.5)
        AssertCondition(174, 'CONST', 4, '7.5');
        // const(-0.50)
        AssertCondition(175, 'CONST', 4, '-0.50');
        // const(100)
        AssertCondition(176, 'CONST', 4, '100');
        // const(00.50)
        AssertCondition(177, 'CONST', 4, '0.50');
        // const(12345678901234.5)
        AssertCondition(178, 'CONST', 4, '12345678901234.5');
        // const(-0.0)
        AssertCondition(179, 'CONST', 4, '0.0');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_DecimalFilter_ListsTheValue()
    // CLAIM: a filter() condition on a Decimal field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // filter(> 1.5)
        AssertCondition(180, 'FILTER', 4, '>1.5');
        // filter(1.50)
        AssertCondition(181, 'FILTER', 4, '1.50');
        // filter(1.5 | 2)
        AssertCondition(182, 'FILTER', 4, '1.5|2');
        // filter(007.5)
        AssertCondition(183, 'FILTER', 4, '7.5');
        // filter(> - 1.5)
        AssertCondition(184, 'FILTER', 4, '>-1.5');
        // filter(1.0 .. 2.00)
        AssertCondition(185, 'FILTER', 4, '1.0..2.00');
        // filter('1.5')
        AssertCondition(186, 'FILTER', 4, '1.5');
        // filter(<1.5)
        AssertCondition(187, 'FILTER', 4, '<1.5');
        // filter(>1.5)
        AssertCondition(188, 'FILTER', 4, '>1.5');
        // filter(<=1.5)
        AssertCondition(189, 'FILTER', 4, '<=1.5');
        // filter(>=1.5)
        AssertCondition(190, 'FILTER', 4, '>=1.5');
        // filter(<>1.5)
        AssertCondition(191, 'FILTER', 4, '<>1.5');
        // filter(=1.5)
        AssertCondition(192, 'FILTER', 4, '=1.5');
        // filter(1.5|9.50)
        AssertCondition(193, 'FILTER', 4, '1.5|9.50');
        // filter(<>1.5&<>9.50)
        AssertCondition(194, 'FILTER', 4, '<>1.5&<>9.50');
        // filter(1.5..9.50)
        AssertCondition(195, 'FILTER', 4, '1.5..9.50');
        // filter(..9.50)
        AssertCondition(196, 'FILTER', 4, '..9.50');
        // filter(1.5..)
        AssertCondition(197, 'FILTER', 4, '1.5..');
        // filter((1.5))
        AssertCondition(198, 'FILTER', 4, '(1.5)');
        // filter(00.50)
        AssertCondition(199, 'FILTER', 4, '0.50');
        // filter(-0.0)
        AssertCondition(200, 'FILTER', 4, '0.0');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_BooleanConst_ListsTheValue()
    // CLAIM: a const() condition on a Boolean field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // const(true)
        AssertCondition(201, 'CONST', 5, '1');
        // const(false)
        AssertCondition(202, 'CONST', 5, '0');
        // const(True)
        AssertCondition(203, 'CONST', 5, '1');
        // const(FALSE)
        AssertCondition(204, 'CONST', 5, '0');
        // const( true )
        AssertCondition(205, 'CONST', 5, '1');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_BooleanFilter_ListsTheValue()
    // CLAIM: a filter() condition on a Boolean field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // filter(true)
        AssertCondition(206, 'FILTER', 5, 'true');
        // filter(false)
        AssertCondition(207, 'FILTER', 5, 'false');
        // filter(True)
        AssertCondition(208, 'FILTER', 5, 'true');
        // filter(<> true)
        AssertCondition(209, 'FILTER', 5, '<>true');
        // filter(true | false)
        AssertCondition(210, 'FILTER', 5, 'true|false');
        // filter(1)
        AssertCondition(211, 'FILTER', 5, '1');
        // filter(<false)
        AssertCondition(212, 'FILTER', 5, '<false');
        // filter(>false)
        AssertCondition(213, 'FILTER', 5, '>false');
        // filter(<=false)
        AssertCondition(214, 'FILTER', 5, '<=false');
        // filter(>=false)
        AssertCondition(215, 'FILTER', 5, '>=false');
        // filter(<>false)
        AssertCondition(216, 'FILTER', 5, '<>false');
        // filter(=false)
        AssertCondition(217, 'FILTER', 5, '=false');
        // filter(false|TRUE)
        AssertCondition(218, 'FILTER', 5, 'false|true');
        // filter(<>false&<>TRUE)
        AssertCondition(219, 'FILTER', 5, '<>false&<>true');
        // filter(false..TRUE)
        AssertCondition(220, 'FILTER', 5, 'false..true');
        // filter(..TRUE)
        AssertCondition(221, 'FILTER', 5, '..true');
        // filter(false..)
        AssertCondition(222, 'FILTER', 5, 'false..');
        // filter((false))
        AssertCondition(223, 'FILTER', 5, '(false)');
        // filter( FALSE )
        AssertCondition(224, 'FILTER', 5, 'false');
        // filter(0)
        AssertCondition(225, 'FILTER', 5, '0');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_CodeConst_ListsTheValue()
    // CLAIM: a const() condition on a Code field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // const('g1')
        AssertCondition(226, 'CONST', 6, 'g1');
        // const('')
        AssertCondition(227, 'CONST', 6, '');
        // const()
        AssertCondition(228, 'CONST', 6, '');
        // const(' x ')
        AssertCondition(229, 'CONST', 6, ' x ');
        // const('O''B')
        AssertCondition(230, 'CONST', 6, 'O''B');
        // const('a|b')
        AssertCondition(231, 'CONST', 6, 'a|b');
        // const('A B')
        AssertCondition(232, 'CONST', 6, 'A B');
        // const('<>A')
        AssertCondition(233, 'CONST', 6, '<>A');
        // const('abcdefghijklmnopqrstuvwxyz0123456789')
        AssertCondition(234, 'CONST', 6, 'abcdefghijklmnopqrstuvwxyz0123');
        // const( 'A' )
        AssertCondition(235, 'CONST', 6, 'A');
        // const('*')
        AssertCondition(236, 'CONST', 6, '*');
        // const(' ')
        AssertCondition(237, 'CONST', 6, ' ');
        // const(<new line> 'x')
        AssertCondition(238, 'CONST', 6, 'x');
        // const('ÄÖÜ é')
        AssertCondition(239, 'CONST', 6, 'ÄÖÜ é');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_CodeFilter_ListsTheValue()
    // CLAIM: a filter() condition on a Code field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // filter('A'|'B')
        AssertCondition(240, 'FILTER', 6, 'A|B');
        // filter('A' | 'B')
        AssertCondition(241, 'FILTER', 6, 'A|B');
        // filter(<>'')
        AssertCondition(242, 'FILTER', 6, '<>''''');
        // filter(<> '')
        AssertCondition(243, 'FILTER', 6, '<>''''');
        // filter('<>X')
        AssertCondition(244, 'FILTER', 6, '<>X');
        // filter('A*')
        AssertCondition(245, 'FILTER', 6, 'A*');
        // filter('A B')
        AssertCondition(246, 'FILTER', 6, 'A B');
        // filter('A'..'C')
        AssertCondition(247, 'FILTER', 6, 'A..C');
        // filter('a b' | 'c')
        AssertCondition(248, 'FILTER', 6, 'a b|c');
        // filter(<>'A' & <>'B')
        AssertCondition(249, 'FILTER', 6, '<>A&<>B');
        // filter('')
        AssertCondition(250, 'FILTER', 6, '''''');
        // filter('O''B')
        AssertCondition(251, 'FILTER', 6, 'O''B');
        // filter('A|B')
        AssertCondition(252, 'FILTER', 6, 'A|B');
        // filter('>5')
        AssertCondition(253, 'FILTER', 6, '>5');
        // filter(<> 'A B')
        AssertCondition(254, 'FILTER', 6, '<>A B');
        // filter(' x ')
        AssertCondition(255, 'FILTER', 6, ' x ');
        // filter('abcdefghijklmnopqrstuvwxyz0123456789')
        AssertCondition(256, 'FILTER', 6, 'abcdefghijklmnopqrstuvwxyz0123');
        // filter('aaaaaaaaaaaaaaaaaaaa'|'bbbbbbbbbbbbbbbbbbbb')
        AssertCondition(257, 'FILTER', 6, 'aaaaaaaaaaaaaaaaaaaa|bbbbbbbbb');
        // filter('A | B')
        AssertCondition(258, 'FILTER', 6, 'A | B');
        // filter('<> X')
        AssertCondition(259, 'FILTER', 6, '<> X');
        // filter(<> '' & <> 'X')
        AssertCondition(260, 'FILTER', 6, '<>''''&<>X');
        // filter('a' | '')
        AssertCondition(261, 'FILTER', 6, 'a|''''');
        // filter('x''y'|'z')
        AssertCondition(262, 'FILTER', 6, 'x''y|z');
        // filter(<>'>5')
        AssertCondition(263, 'FILTER', 6, '<>>5');
        // filter('A' .. )
        AssertCondition(264, 'FILTER', 6, 'A..');
        // filter( .. 'C')
        AssertCondition(265, 'FILTER', 6, '..C');
        // filter( 'A' )
        AssertCondition(266, 'FILTER', 6, 'A');
        // filter(<>'a b'&<>'c d')
        AssertCondition(267, 'FILTER', 6, '<>a b&<>c d');
        // filter(>='A' & <='C')
        AssertCondition(268, 'FILTER', 6, '>=A&<=C');
        // filter('%1')
        AssertCondition(269, 'FILTER', 6, '%1');
        // filter('A&B')
        AssertCondition(270, 'FILTER', 6, 'A&B');
        // filter('(A)')
        AssertCondition(271, 'FILTER', 6, '(A)');
        // filter('@a*')
        AssertCondition(272, 'FILTER', 6, '@a*');
        // filter('A?')
        AssertCondition(273, 'FILTER', 6, 'A?');
        // filter(' ')
        AssertCondition(274, 'FILTER', 6, ''' ''');
        // filter(<'a')
        AssertCondition(275, 'FILTER', 6, '<a');
        // filter(>'a')
        AssertCondition(276, 'FILTER', 6, '>a');
        // filter(<='a')
        AssertCondition(277, 'FILTER', 6, '<=a');
        // filter(>='a')
        AssertCondition(278, 'FILTER', 6, '>=a');
        // filter(<>'a')
        AssertCondition(279, 'FILTER', 6, '<>a');
        // filter(='a')
        AssertCondition(280, 'FILTER', 6, '=a');
        // filter('a'|'b c')
        AssertCondition(281, 'FILTER', 6, 'a|b c');
        // filter(<>'a'&<>'b c')
        AssertCondition(282, 'FILTER', 6, '<>a&<>b c');
        // filter('a'..'b c')
        AssertCondition(283, 'FILTER', 6, 'a..b c');
        // filter(..'b c')
        AssertCondition(284, 'FILTER', 6, '..b c');
        // filter('a'..)
        AssertCondition(285, 'FILTER', 6, 'a..');
        // filter(('a'))
        AssertCondition(286, 'FILTER', 6, '(a)');
        // filter('a'<new line> | 'b')
        AssertCondition(287, 'FILTER', 6, 'a|b');
        // filter('A'''|'B')
        AssertCondition(288, 'FILTER', 6, 'A''|B');
        // filter('a'|'b'|'c')
        AssertCondition(289, 'FILTER', 6, 'a|b|c');
        // filter('ÄÖÜ é')
        AssertCondition(290, 'FILTER', 6, 'ÄÖÜ é');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_TextConst_ListsTheValue()
    // CLAIM: a const() condition on a Text field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // const('AbC d')
        AssertCondition(291, 'CONST', 7, 'AbC d');
        // const('')
        AssertCondition(292, 'CONST', 7, '');
        // const('abcdefghijklmnopqrst')
        AssertCondition(293, 'CONST', 7, 'abcdefghijklmnopqrst');
        // const()
        AssertCondition(294, 'CONST', 7, '');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_TextFilter_ListsTheValue()
    // CLAIM: a filter() condition on a Text field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // filter(<> 'x y')
        AssertCondition(295, 'FILTER', 7, '<>x y');
        // filter('a  b')
        AssertCondition(296, 'FILTER', 7, 'a  b');
        // filter(<>'')
        AssertCondition(297, 'FILTER', 7, '<>''''');
        // filter(<'a')
        AssertCondition(298, 'FILTER', 7, '<a');
        // filter(>'a')
        AssertCondition(299, 'FILTER', 7, '>a');
        // filter(<='a')
        AssertCondition(300, 'FILTER', 7, '<=a');
        // filter(>='a')
        AssertCondition(301, 'FILTER', 7, '>=a');
        // filter(<>'a')
        AssertCondition(302, 'FILTER', 7, '<>a');
        // filter(='a')
        AssertCondition(303, 'FILTER', 7, '=a');
        // filter('a'|'b c')
        AssertCondition(304, 'FILTER', 7, 'a|b c');
        // filter(<>'a'&<>'b c')
        AssertCondition(305, 'FILTER', 7, '<>a&<>b c');
        // filter('a'..'b c')
        AssertCondition(306, 'FILTER', 7, 'a..b c');
        // filter(..'b c')
        AssertCondition(307, 'FILTER', 7, '..b c');
        // filter('a'..)
        AssertCondition(308, 'FILTER', 7, 'a..');
        // filter(('a'))
        AssertCondition(309, 'FILTER', 7, '(a)');
        // filter('a&b'|'c d')
        AssertCondition(310, 'FILTER', 7, 'a&b|c d');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_OptionConst_ListsTheValue()
    // CLAIM: a const() condition on a Option field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // const(A)
        AssertCondition(311, 'CONST', 8, '1');
        // const("B C")
        AssertCondition(312, 'CONST', 8, '2');
        // const(" ")
        AssertCondition(313, 'CONST', 8, '0');
        // const(a)
        AssertCondition(314, 'CONST', 8, '1');
        // const(1)
        AssertCondition(315, 'CONST', 8, '1');
        // const(2)
        AssertCondition(316, 'CONST', 8, '2');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_OptionFilter_ListsTheValue()
    // CLAIM: a filter() condition on a Option field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // filter(A|"B C")
        AssertCondition(317, 'FILTER', 8, '1|2');
        // filter(<> A)
        AssertCondition(318, 'FILTER', 8, '<>1');
        // filter(<>"B C")
        AssertCondition(319, 'FILTER', 8, '<>2');
        // filter(A ..)
        AssertCondition(320, 'FILTER', 8, '1..');
        // filter(.. A)
        AssertCondition(321, 'FILTER', 8, '..1');
        // filter(> " " & < "B C")
        AssertCondition(322, 'FILTER', 8, '>0&<2');
        // filter(A)
        AssertCondition(323, 'FILTER', 8, '1');
        // filter(<> " ")
        AssertCondition(324, 'FILTER', 8, '<>0');
        // filter(A|<>"B C")
        AssertCondition(325, 'FILTER', 8, '1|<>2');
        // filter(A .. "B C")
        AssertCondition(326, 'FILTER', 8, '1..2');
        // filter(0)
        AssertCondition(327, 'FILTER', 8, '0');
        // filter(1)
        AssertCondition(328, 'FILTER', 8, '1');
        // filter('A')
        AssertCondition(329, 'FILTER', 8, 'A');
        // filter(<A)
        AssertCondition(330, 'FILTER', 8, '<1');
        // filter(>A)
        AssertCondition(331, 'FILTER', 8, '>1');
        // filter(<=A)
        AssertCondition(332, 'FILTER', 8, '<=1');
        // filter(>=A)
        AssertCondition(333, 'FILTER', 8, '>=1');
        // filter(<>A)
        AssertCondition(334, 'FILTER', 8, '<>1');
        // filter(=A)
        AssertCondition(335, 'FILTER', 8, '=1');
        // filter(<>A&<>"B C")
        AssertCondition(336, 'FILTER', 8, '<>1&<>2');
        // filter(A.."B C")
        AssertCondition(337, 'FILTER', 8, '1..2');
        // filter(.."B C")
        AssertCondition(338, 'FILTER', 8, '..2');
        // filter(A..)
        AssertCondition(339, 'FILTER', 8, '1..');
        // filter((A))
        AssertCondition(340, 'FILTER', 8, '(1)');
        // filter("B C"|"A")
        AssertCondition(341, 'FILTER', 8, '2|1');
        // filter(2)
        AssertCondition(342, 'FILTER', 8, '2');
        // filter(<>1)
        AssertCondition(343, 'FILTER', 8, '<>1');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_EnumConst_ListsTheValue()
    // CLAIM: a const() condition on a Enum field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // const(Light)
        AssertCondition(344, 'CONST', 9, '0');
        // const("Very Dark")
        AssertCondition(345, 'CONST', 9, '1');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_EnumFilter_ListsTheValue()
    // CLAIM: a filter() condition on a Enum field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // filter(Light | "Very Dark")
        AssertCondition(346, 'FILTER', 9, '0|1');
        // filter(<> Light)
        AssertCondition(347, 'FILTER', 9, '<>0');
        // filter(Light ..)
        AssertCondition(348, 'FILTER', 9, '0..');
        // filter(Light|"Very Dark"|Light)
        AssertCondition(349, 'FILTER', 9, '0|1|0');
        // filter(>Light & <"Very Dark")
        AssertCondition(350, 'FILTER', 9, '>0&<1');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_EnumWithGapsConst_ListsTheValue()
    // CLAIM: a const() condition on a EnumWithGaps field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // const(Low)
        AssertCondition(351, 'CONST', 10, '0');
        // const("Very High")
        AssertCondition(352, 'CONST', 10, '9');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_EnumWithGapsFilter_ListsTheValue()
    // CLAIM: a filter() condition on a EnumWithGaps field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // filter(Low | "Very High")
        AssertCondition(353, 'FILTER', 10, '0|9');
        // filter(<> Low)
        AssertCondition(354, 'FILTER', 10, '<>0');
        // filter(Mid ..)
        AssertCondition(355, 'FILTER', 10, '5..');
        // filter(<Mid)
        AssertCondition(356, 'FILTER', 10, '<5');
        // filter(>Mid)
        AssertCondition(357, 'FILTER', 10, '>5');
        // filter(<=Mid)
        AssertCondition(358, 'FILTER', 10, '<=5');
        // filter(>=Mid)
        AssertCondition(359, 'FILTER', 10, '>=5');
        // filter(<>Mid)
        AssertCondition(360, 'FILTER', 10, '<>5');
        // filter(=Mid)
        AssertCondition(361, 'FILTER', 10, '=5');
        // filter(Mid|"Very High")
        AssertCondition(362, 'FILTER', 10, '5|9');
        // filter(<>Mid&<>"Very High")
        AssertCondition(363, 'FILTER', 10, '<>5&<>9');
        // filter(Mid.."Very High")
        AssertCondition(364, 'FILTER', 10, '5..9');
        // filter(.."Very High")
        AssertCondition(365, 'FILTER', 10, '..9');
        // filter(Mid..)
        AssertCondition(366, 'FILTER', 10, '5..');
        // filter((Mid))
        AssertCondition(367, 'FILTER', 10, '(5)');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_DateConst_ListsTheValue()
    // CLAIM: a const() condition on a Date field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // const(0D)
        AssertCondition(368, 'CONST', 11, '0001-01-01T00:00:00.0000000');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_DateFilter_ListsTheValue()
    // CLAIM: a filter() condition on a Date field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // filter(<> 0D)
        AssertCondition(369, 'FILTER', 11, '<>''''');
        // filter(0D)
        AssertCondition(370, 'FILTER', 11, '''''');
        // filter(> 0D)
        AssertCondition(371, 'FILTER', 11, '>''''');
        // filter(0D .. )
        AssertCondition(372, 'FILTER', 11, '''''..');
        // filter(<0D)
        AssertCondition(373, 'FILTER', 11, '<''''');
        // filter(>0D)
        AssertCondition(374, 'FILTER', 11, '>''''');
        // filter(<=0D)
        AssertCondition(375, 'FILTER', 11, '<=''''');
        // filter(>=0D)
        AssertCondition(376, 'FILTER', 11, '>=''''');
        // filter(<>0D)
        AssertCondition(377, 'FILTER', 11, '<>''''');
        // filter(=0D)
        AssertCondition(378, 'FILTER', 11, '=''''');
        // filter(0D|0D)
        AssertCondition(379, 'FILTER', 11, '''''|''''');
        // filter(<>0D&<>0D)
        AssertCondition(380, 'FILTER', 11, '<>''''&<>''''');
        // filter(0D..0D)
        AssertCondition(381, 'FILTER', 11, '''''..''''');
        // filter(..0D)
        AssertCondition(382, 'FILTER', 11, '..''''');
        // filter(0D..)
        AssertCondition(383, 'FILTER', 11, '''''..');
        // filter((0D))
        AssertCondition(384, 'FILTER', 11, '('''')');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_TimeConst_ListsTheValue()
    // CLAIM: a const() condition on a Time field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // const(0T)
        AssertCondition(385, 'CONST', 12, '0001-01-01T00:00:00.0000000');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_TimeFilter_ListsTheValue()
    // CLAIM: a filter() condition on a Time field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // filter(<> 0T)
        AssertCondition(386, 'FILTER', 12, '<>0T');
        // filter(0T)
        AssertCondition(387, 'FILTER', 12, '0T');
        // filter(> 0T)
        AssertCondition(388, 'FILTER', 12, '>0T');
        // filter(<0T)
        AssertCondition(389, 'FILTER', 12, '<0T');
        // filter(>0T)
        AssertCondition(390, 'FILTER', 12, '>0T');
        // filter(<=0T)
        AssertCondition(391, 'FILTER', 12, '<=0T');
        // filter(>=0T)
        AssertCondition(392, 'FILTER', 12, '>=0T');
        // filter(<>0T)
        AssertCondition(393, 'FILTER', 12, '<>0T');
        // filter(=0T)
        AssertCondition(394, 'FILTER', 12, '=0T');
        // filter(0T|0T)
        AssertCondition(395, 'FILTER', 12, '0T|0T');
        // filter(<>0T&<>0T)
        AssertCondition(396, 'FILTER', 12, '<>0T&<>0T');
        // filter(0T..0T)
        AssertCondition(397, 'FILTER', 12, '0T..0T');
        // filter(..0T)
        AssertCondition(398, 'FILTER', 12, '..0T');
        // filter(0T..)
        AssertCondition(399, 'FILTER', 12, '0T..');
        // filter((0T))
        AssertCondition(400, 'FILTER', 12, '(0T)');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_DateTimeConst_ListsTheValue()
    // CLAIM: a const() condition on a DateTime field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // const(0DT)
        AssertCondition(401, 'CONST', 13, '0001-01-01T00:00:00.0000000');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_GuidConst_ListsTheValue()
    // CLAIM: a const() condition on a Guid field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // const('{00000000-0000-0000-0000-000000000001}')
        AssertCondition(402, 'CONST', 14, '{00000000-0000-0000-0000-00000');
        // const('')
        AssertCondition(403, 'CONST', 14, '');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_GuidFilter_ListsTheValue()
    // CLAIM: a filter() condition on a Guid field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // filter(<> '')
        AssertCondition(404, 'FILTER', 14, '<>''''');
        // filter('{00000000-0000-0000-0000-000000000001}')
        AssertCondition(405, 'FILTER', 14, '{00000000-0000-0000-0000-00000');
        // filter(<'')
        AssertCondition(406, 'FILTER', 14, '<''''');
        // filter(>'')
        AssertCondition(407, 'FILTER', 14, '>''''');
        // filter(<='')
        AssertCondition(408, 'FILTER', 14, '<=''''');
        // filter(>='')
        AssertCondition(409, 'FILTER', 14, '>=''''');
        // filter(<>'')
        AssertCondition(410, 'FILTER', 14, '<>''''');
        // filter(='')
        AssertCondition(411, 'FILTER', 14, '=''''');
        // filter(''|'')
        AssertCondition(412, 'FILTER', 14, '''''|''''');
        // filter(<>''&<>'')
        AssertCondition(413, 'FILTER', 14, '<>''''&<>''''');
        // filter(''..'')
        AssertCondition(414, 'FILTER', 14, '''''..''''');
        // filter(..'')
        AssertCondition(415, 'FILTER', 14, '..''''');
        // filter(''..)
        AssertCondition(416, 'FILTER', 14, '''''..');
        // filter((''))
        AssertCondition(417, 'FILTER', 14, '('''')');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_DurationFilter_ListsTheValue()
    // CLAIM: a filter() condition on a Duration field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // filter(> 5)
        AssertCondition(418, 'FILTER', 15, '>5');
        // filter(<1)
        AssertCondition(419, 'FILTER', 15, '<1');
        // filter(>1)
        AssertCondition(420, 'FILTER', 15, '>1');
        // filter(<=1)
        AssertCondition(421, 'FILTER', 15, '<=1');
        // filter(>=1)
        AssertCondition(422, 'FILTER', 15, '>=1');
        // filter(<>1)
        AssertCondition(423, 'FILTER', 15, '<>1');
        // filter(=1)
        AssertCondition(424, 'FILTER', 15, '=1');
        // filter(1|9)
        AssertCondition(425, 'FILTER', 15, '1|9');
        // filter(<>1&<>9)
        AssertCondition(426, 'FILTER', 15, '<>1&<>9');
        // filter(1..9)
        AssertCondition(427, 'FILTER', 15, '1..9');
        // filter(..9)
        AssertCondition(428, 'FILTER', 15, '..9');
        // filter(1..)
        AssertCondition(429, 'FILTER', 15, '1..');
        // filter((1))
        AssertCondition(430, 'FILTER', 15, '(1)');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_DateFormulaFilter_ListsTheValue()
    // CLAIM: a filter() condition on a DateFormula field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // filter(<> '')
        AssertCondition(431, 'FILTER', 16, '<>''''');
        // filter(<'')
        AssertCondition(432, 'FILTER', 16, '<''''');
        // filter(>'')
        AssertCondition(433, 'FILTER', 16, '>''''');
        // filter(<='')
        AssertCondition(434, 'FILTER', 16, '<=''''');
        // filter(>='')
        AssertCondition(435, 'FILTER', 16, '>=''''');
        // filter(<>'')
        AssertCondition(436, 'FILTER', 16, '<>''''');
        // filter(='')
        AssertCondition(437, 'FILTER', 16, '=''''');
        // filter(''|'')
        AssertCondition(438, 'FILTER', 16, '''''|''''');
        // filter(<>''&<>'')
        AssertCondition(439, 'FILTER', 16, '<>''''&<>''''');
        // filter(''..'')
        AssertCondition(440, 'FILTER', 16, '''''..''''');
        // filter(..'')
        AssertCondition(441, 'FILTER', 16, '..''''');
        // filter(''..)
        AssertCondition(442, 'FILTER', 16, '''''..');
        // filter((''))
        AssertCondition(443, 'FILTER', 16, '('''')');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_FlowFieldIntegerConst_ListsTheValue()
    // CLAIM: a const() condition on a FlowFieldInteger field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // const(1)
        AssertCondition(444, 'CONST', 18, '1');
        // const(0)
        AssertCondition(445, 'CONST', 18, '0');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_FlowFieldIntegerFilter_ListsTheValue()
    // CLAIM: a filter() condition on a FlowFieldInteger field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // filter(<> 0)
        AssertCondition(446, 'FILTER', 18, '<>0');
        // filter(1 .. 3)
        AssertCondition(447, 'FILTER', 18, '1..3');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_FlowFieldBooleanConst_ListsTheValue()
    // CLAIM: a const() condition on a FlowFieldBoolean field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // const(true)
        AssertCondition(448, 'CONST', 19, '1');
        // const(false)
        AssertCondition(449, 'CONST', 19, '0');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_FlowFieldBooleanFilter_ListsTheValue()
    // CLAIM: a filter() condition on a FlowFieldBoolean field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // filter(true)
        AssertCondition(450, 'FILTER', 19, 'true');
        // filter(false)
        AssertCondition(451, 'FILTER', 19, 'false');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_FlowFilterConst_ListsTheValue()
    // CLAIM: a const() condition on a FlowFilter field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // const('T')
        AssertCondition(452, 'CONST', 20, 'T');
        // const('')
        AssertCondition(453, 'CONST', 20, '');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_FlowFilterFilter_ListsTheValue()
    // CLAIM: a filter() condition on a FlowFilter field lists its Condition Value as Business Central writes it, not as the property does.
    begin
        Initialize();

        // filter(<> 'T')
        AssertCondition(454, 'FILTER', 20, '<>T');
        // filter('A'|'B')
        AssertCondition(455, 'FILTER', 20, 'A|B');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_QualifiedConstant_ListsTheNumber()
    // CLAIM: Database:: and Page:: list the object id, a member qualified with the condition field or its enum lists the member number.
    begin
        Initialize();

        AssertCondition(900, 'CONST', 2, Format(Database::"ALT Relation Parent B", 0, 9));
        AssertCondition(901, 'FILTER', 2, Format(Database::"ALT Relation Parent B", 0, 9));
        AssertCondition(902, 'CONST', 8, '1');
        AssertCondition(903, 'CONST', 10, '5');
        AssertCondition(904, 'FILTER', 10, '5|0');
        AssertCondition(905, 'CONST', 2, Format(Page::"REL Meta Value Page", 0, 9));
    end;

    [Test]
    procedure Record_TableRelationsMetadata_SeveralConditions_EachRowListsItsOwnValue()
    // CLAIM: an arm with several conditions, keywords in other case and a where() beside a condition list each value by the same rules.
    begin
        Initialize();

        AssertRow(910, 1, 1, 'FILTER', 6, 'a|b');
        AssertRow(910, 1, 2, 'FILTER', 2, '<>7');
        AssertRow(910, 1, 3, 'CONST', 5, '1');
        AssertRow(910, 2, 1, 'CONST', 4, '1.50');
        AssertCondition(911, 'CONST', 2, '5');
        AssertCondition(912, 'FILTER', 2, '<>5');
        AssertCondition(913, 'CONST', 6, 'x');
        AssertCondition(914, 'FILTER', 6, 'x');
    end;

    [Test]
    procedure Record_TableRelationsMetadata_RelationOfATableExtension_ListsTheValueTheSameWay()
    // CLAIM: a relation a table extension sets, on a field it adds or on a field without one, lists its values by the same rules.
    begin
        Initialize();

        AssertRow(915, 1, 1, 'CONST', 2, '7');
        AssertRow(915, 2, 1, 'FILTER', 5, 'true');
        AssertCondition(920, 'CONST', 2, '5');
        AssertCondition(921, 'FILTER', 6, '<>y');
    end;

    local procedure AssertCondition(FieldNo: Integer; ConditionType: Text; ConditionFieldNo: Integer; ConditionValue: Text)
    var
        Relations: Record "Table Relations Metadata";
    begin
        AssertRow(FieldNo, 1, 1, ConditionType, ConditionFieldNo, ConditionValue);
        Relations.SetRange("Table ID", Database::"REL Meta Value Line");
        Relations.SetRange("Field No.", FieldNo);
        Relations.SetRange("Relation No.", 1);
        Assert.AreEqual(1, Relations.Count(), StrSubstNo('field %1: rows of the first arm', FieldNo));
    end;

    local procedure AssertRow(FieldNo: Integer; RelationNo: Integer; ConditionNo: Integer; ConditionType: Text; ConditionFieldNo: Integer; ConditionValue: Text)
    var
        Relations: Record "Table Relations Metadata";
    begin
        Relations.SetRange("Table ID", Database::"REL Meta Value Line");
        Relations.SetRange("Field No.", FieldNo);
        Relations.SetRange("Relation No.", RelationNo);
        Relations.SetRange("Condition No.", ConditionNo);
        Assert.IsTrue(Relations.FindFirst(), StrSubstNo('field %1, arm %2, condition %3: no row', FieldNo, RelationNo, ConditionNo));
        Assert.AreEqual(ConditionType, Format(Relations."Condition Type"), StrSubstNo('field %1: Condition Type', FieldNo));
        Assert.AreEqual(ConditionFieldNo, Relations."Condition Field No.", StrSubstNo('field %1: Condition Field No.', FieldNo));
        Assert.AreEqual(ConditionValue, Relations."Condition Value", StrSubstNo('field %1, arm %2, condition %3: Condition Value', FieldNo, RelationNo, ConditionNo));
    end;

    local procedure Initialize()
    begin
        // Table Relations Metadata is a read-only system virtual table -- nothing to DeleteAll.
    end;
}
