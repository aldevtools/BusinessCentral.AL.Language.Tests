// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-interfaces-in-al
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160); the "LT IWF ..." objects of the internals fixture app
//   (tests/al-language-internals-fixture/LTIWFCrossAppWide.al)
// local object: the extends clause of each interface is what the test checks, so each cell has interfaces and a codeunit of its own
// Facts: interfaces that extend a list and span two apps, next to the cells of "LT IX CrossApp Test" (LTIXCImplX2.Codeunit.al; al-runner
//   issue 10632). Every cell calls each member through the derived interface, assigns it to each of its bases, calls each member through
//   each base and asks each base `is` the derived interface (Yes in every cell). The members always answer.
//   - ListOfThree, ListOfTwelve: a list declared in the other app over three and over twelve roots, implemented by a codeunit of this
//     app, by a codeunit of the other app and by an enum of the other app. LocalExtendsListOfThree: a local interface over the list.
//   - ListOfOtherApp_Beside..., LocalBase_Beside..., TwoListsOfOtherApp, ChainOfOtherApp_..., OneBaseInterfaceOfOtherApp_...: a list,
//     a chain or a one-base interface of the other app as one of several bases of a local list, next to a local base (either order), a
//     root of the other app, its own root, a local list, a second list of the other app (also with a root in both).
//     LocalInterfaceOverListOfOtherApp_BesideLocalBase: the same with one more local interface in between.
//   - ListOfOtherApp_Over..., ListOfOtherApp_OneRootTwice: lists of the other app over a list or one-base interfaces of that app.
//   - LocalInterfaceOverRootOfOtherApp_InLocalList, RootOfOtherApp_UnderTwoLocalInterfaces, RootOfOtherApp_DirectAndThroughLocalInterface:
//     a root of the other app reached through local one-base interfaces.
//   - TwoListsOfOtherApp_NoLocalInterface, LocalListBesideListOfOtherApp: two lists over one root, each with a codeunit of its own.
//   - RootOfOtherApp_MemberAgainWithOtherTypes: a member declared again with another type or object is another member.
//     Its interface has both members and the argument picks one. An Option variable picks the Integer member, not the Option one
//     (through the base, which has only the Option member, the same variable calls that one).
//   The same types declared again do not compile: must-not-compile cases 3930 to 3934.
//   NOT a test: a member with a Page parameter that stands in interfaces of both apps. The compiler (AL 18.1) reports AL0868 for two bases
//   or not, depending on the other interfaces in the file, and does not report AL0867 for a member declared again.
//   Not measured, so a runner must refuse these shapes: a default member in one of these families; an enum of this app that implements one; the
//   member with a Page parameter.
// Probe: values measured on BC 29.0 (29.0.54011.55816).
// BC versions: 27.5+
codeunit 92131 "LT IWC Impl T3" implements "LT IWF T3 FL"
{
    procedure T3FL(): Text
    begin
        exit('local fl');
    end;

    procedure T3A(): Text
    begin
        exit('local a');
    end;

    procedure T3B(): Text
    begin
        exit('local b');
    end;

    procedure T3C(): Text
    begin
        exit('local c');
    end;
}

codeunit 92132 "LT IWC Impl T12" implements "LT IWF T12 FL"
{
    procedure T12FL(): Text
    begin
        exit('local fl');
    end;

    procedure T12R1(): Text
    begin
        exit('local r1');
    end;

    procedure T12R2(): Text
    begin
        exit('local r2');
    end;

    procedure T12R3(): Text
    begin
        exit('local r3');
    end;

    procedure T12R4(): Text
    begin
        exit('local r4');
    end;

    procedure T12R5(): Text
    begin
        exit('local r5');
    end;

    procedure T12R6(): Text
    begin
        exit('local r6');
    end;

    procedure T12R7(): Text
    begin
        exit('local r7');
    end;

    procedure T12R8(): Text
    begin
        exit('local r8');
    end;

    procedure T12R9(): Text
    begin
        exit('local r9');
    end;

    procedure T12R10(): Text
    begin
        exit('local r10');
    end;

    procedure T12R11(): Text
    begin
        exit('local r11');
    end;

    procedure T12R12(): Text
    begin
        exit('local r12');
    end;
}

interface "LT IWC E3 Y" extends "LT IWF E3 FL"
{
    procedure E3Y(): Text;
}

codeunit 92133 "LT IWC Impl E3" implements "LT IWC E3 Y"
{
    procedure E3Y(): Text
    begin
        exit('local y');
    end;

    procedure E3FL(): Text
    begin
        exit('local fl');
    end;

    procedure E3A(): Text
    begin
        exit('local a');
    end;

    procedure E3B(): Text
    begin
        exit('local b');
    end;

    procedure E3C(): Text
    begin
        exit('local c');
    end;
}

interface "LT IWC BL L"
{
    procedure BLL(): Text;
}

interface "LT IWC BL X" extends "LT IWF BL FL", "LT IWC BL L"
{
    procedure BLX(): Text;
}

codeunit 92134 "LT IWC Impl BL" implements "LT IWC BL X"
{
    procedure BLX(): Text
    begin
        exit('local x');
    end;

    procedure BLFL(): Text
    begin
        exit('local fl');
    end;

    procedure BLA(): Text
    begin
        exit('local a');
    end;

    procedure BLB(): Text
    begin
        exit('local b');
    end;

    procedure BLL(): Text
    begin
        exit('local l');
    end;
}

interface "LT IWC LB L"
{
    procedure LBL(): Text;
}

interface "LT IWC LB X" extends "LT IWC LB L", "LT IWF LB FL"
{
    procedure LBX(): Text;
}

codeunit 92135 "LT IWC Impl LB" implements "LT IWC LB X"
{
    procedure LBX(): Text
    begin
        exit('local x');
    end;

    procedure LBL(): Text
    begin
        exit('local l');
    end;

    procedure LBFL(): Text
    begin
        exit('local fl');
    end;

    procedure LBA(): Text
    begin
        exit('local a');
    end;

    procedure LBB(): Text
    begin
        exit('local b');
    end;
}

interface "LT IWC WR L"
{
    procedure WRL(): Text;
}

interface "LT IWC WR Y" extends "LT IWF WR FL"
{
    procedure WRY(): Text;
}

interface "LT IWC WR X" extends "LT IWC WR Y", "LT IWC WR L"
{
    procedure WRX(): Text;
}

codeunit 92136 "LT IWC Impl WR" implements "LT IWC WR X"
{
    procedure WRX(): Text
    begin
        exit('local x');
    end;

    procedure WRY(): Text
    begin
        exit('local y');
    end;

    procedure WRFL(): Text
    begin
        exit('local fl');
    end;

    procedure WRA(): Text
    begin
        exit('local a');
    end;

    procedure WRB(): Text
    begin
        exit('local b');
    end;

    procedure WRL(): Text
    begin
        exit('local l');
    end;
}

interface "LT IWC BR X" extends "LT IWF BR FL", "LT IWF BR C"
{
    procedure BRX(): Text;
}

codeunit 92137 "LT IWC Impl BR" implements "LT IWC BR X"
{
    procedure BRX(): Text
    begin
        exit('local x');
    end;

    procedure BRFL(): Text
    begin
        exit('local fl');
    end;

    procedure BRA(): Text
    begin
        exit('local a');
    end;

    procedure BRB(): Text
    begin
        exit('local b');
    end;

    procedure BRC(): Text
    begin
        exit('local c');
    end;
}

interface "LT IWC OR X" extends "LT IWF OR FL", "LT IWF OR A"
{
    procedure ORX(): Text;
}

codeunit 92138 "LT IWC Impl OR" implements "LT IWC OR X"
{
    procedure ORX(): Text
    begin
        exit('local x');
    end;

    procedure ORFL(): Text
    begin
        exit('local fl');
    end;

    procedure ORA(): Text
    begin
        exit('local a');
    end;

    procedure ORB(): Text
    begin
        exit('local b');
    end;
}

interface "LT IWC LL L"
{
    procedure LLL(): Text;
}

interface "LT IWC LL M"
{
    procedure LLM(): Text;
}

interface "LT IWC LL K" extends "LT IWC LL L", "LT IWC LL M"
{
    procedure LLK(): Text;
}

interface "LT IWC LL X" extends "LT IWF LL FL", "LT IWC LL K"
{
    procedure LLX(): Text;
}

codeunit 92139 "LT IWC Impl LL" implements "LT IWC LL X"
{
    procedure LLX(): Text
    begin
        exit('local x');
    end;

    procedure LLFL(): Text
    begin
        exit('local fl');
    end;

    procedure LLA(): Text
    begin
        exit('local a');
    end;

    procedure LLB(): Text
    begin
        exit('local b');
    end;

    procedure LLK(): Text
    begin
        exit('local k');
    end;

    procedure LLL(): Text
    begin
        exit('local l');
    end;

    procedure LLM(): Text
    begin
        exit('local m');
    end;
}

interface "LT IWC TL X" extends "LT IWF TL FL", "LT IWF TL FM"
{
    procedure TLX(): Text;
}

codeunit 92140 "LT IWC Impl TL" implements "LT IWC TL X"
{
    procedure TLX(): Text
    begin
        exit('local x');
    end;

    procedure TLFL(): Text
    begin
        exit('local fl');
    end;

    procedure TLA(): Text
    begin
        exit('local a');
    end;

    procedure TLB(): Text
    begin
        exit('local b');
    end;

    procedure TLFM(): Text
    begin
        exit('local fm');
    end;

    procedure TLC(): Text
    begin
        exit('local c');
    end;

    procedure TLD(): Text
    begin
        exit('local d');
    end;
}

interface "LT IWC SR X" extends "LT IWF SR FL", "LT IWF SR FM"
{
    procedure SRX(): Text;
}

codeunit 92141 "LT IWC Impl SR" implements "LT IWC SR X"
{
    procedure SRX(): Text
    begin
        exit('local x');
    end;

    procedure SRFL(): Text
    begin
        exit('local fl');
    end;

    procedure SRA(): Text
    begin
        exit('local a');
    end;

    procedure SRB(): Text
    begin
        exit('local b');
    end;

    procedure SRFM(): Text
    begin
        exit('local fm');
    end;

    procedure SRC(): Text
    begin
        exit('local c');
    end;
}

interface "LT IWC TB L"
{
    procedure TBL(): Text;
}

interface "LT IWC TB X" extends "LT IWF TB FL", "LT IWC TB L", "LT IWF TB C"
{
    procedure TBX(): Text;
}

codeunit 92142 "LT IWC Impl TB" implements "LT IWC TB X"
{
    procedure TBX(): Text
    begin
        exit('local x');
    end;

    procedure TBFL(): Text
    begin
        exit('local fl');
    end;

    procedure TBA(): Text
    begin
        exit('local a');
    end;

    procedure TBB(): Text
    begin
        exit('local b');
    end;

    procedure TBL(): Text
    begin
        exit('local l');
    end;

    procedure TBC(): Text
    begin
        exit('local c');
    end;
}

interface "LT IWC CB L"
{
    procedure CBL(): Text;
}

interface "LT IWC CB X" extends "LT IWF CB FC", "LT IWC CB L"
{
    procedure CBX(): Text;
}

codeunit 92143 "LT IWC Impl CB" implements "LT IWC CB X"
{
    procedure CBX(): Text
    begin
        exit('local x');
    end;

    procedure CBFC(): Text
    begin
        exit('local fc');
    end;

    procedure CBFL(): Text
    begin
        exit('local fl');
    end;

    procedure CBA(): Text
    begin
        exit('local a');
    end;

    procedure CBB(): Text
    begin
        exit('local b');
    end;

    procedure CBL(): Text
    begin
        exit('local l');
    end;
}

interface "LT IWC OB L"
{
    procedure OBL(): Text;
}

interface "LT IWC OB X" extends "LT IWF OB FO", "LT IWC OB L"
{
    procedure OBX(): Text;
}

codeunit 92144 "LT IWC Impl OB" implements "LT IWC OB X"
{
    procedure OBX(): Text
    begin
        exit('local x');
    end;

    procedure OBFO(): Text
    begin
        exit('local fo');
    end;

    procedure OBA(): Text
    begin
        exit('local a');
    end;

    procedure OBL(): Text
    begin
        exit('local l');
    end;
}

codeunit 92145 "LT IWC Impl NL" implements "LT IWF NL FM"
{
    procedure NLFM(): Text
    begin
        exit('local fm');
    end;

    procedure NLFL(): Text
    begin
        exit('local fl');
    end;

    procedure NLA(): Text
    begin
        exit('local a');
    end;

    procedure NLB(): Text
    begin
        exit('local b');
    end;

    procedure NLC(): Text
    begin
        exit('local c');
    end;
}

codeunit 92146 "LT IWC Impl NO" implements "LT IWF NO FL"
{
    procedure NOFL(): Text
    begin
        exit('local fl');
    end;

    procedure NOFO(): Text
    begin
        exit('local fo');
    end;

    procedure NOA(): Text
    begin
        exit('local a');
    end;

    procedure NOB(): Text
    begin
        exit('local b');
    end;
}

codeunit 92147 "LT IWC Impl FD" implements "LT IWF FD FL"
{
    procedure FDFL(): Text
    begin
        exit('local fl');
    end;

    procedure FDFO(): Text
    begin
        exit('local fo');
    end;

    procedure FDA(): Text
    begin
        exit('local a');
    end;

    procedure FDFP(): Text
    begin
        exit('local fp');
    end;
}

interface "LT IWC LO L"
{
    procedure LOL(): Text;
}

interface "LT IWC LO Y" extends "LT IWF LO A"
{
    procedure LOY(): Text;
}

interface "LT IWC LO X" extends "LT IWC LO Y", "LT IWC LO L"
{
    procedure LOX(): Text;
}

codeunit 92148 "LT IWC Impl LO" implements "LT IWC LO X"
{
    procedure LOX(): Text
    begin
        exit('local x');
    end;

    procedure LOY(): Text
    begin
        exit('local y');
    end;

    procedure LOA(): Text
    begin
        exit('local a');
    end;

    procedure LOL(): Text
    begin
        exit('local l');
    end;
}

interface "LT IWC LD Y" extends "LT IWF LD A"
{
    procedure LDY(): Text;
}

interface "LT IWC LD Z" extends "LT IWF LD A"
{
    procedure LDZ(): Text;
}

interface "LT IWC LD X" extends "LT IWC LD Y", "LT IWC LD Z"
{
    procedure LDX(): Text;
}

codeunit 92149 "LT IWC Impl LD" implements "LT IWC LD X"
{
    procedure LDX(): Text
    begin
        exit('local x');
    end;

    procedure LDY(): Text
    begin
        exit('local y');
    end;

    procedure LDA(): Text
    begin
        exit('local a');
    end;

    procedure LDZ(): Text
    begin
        exit('local z');
    end;
}

interface "LT IWC DD Y" extends "LT IWF DD A"
{
    procedure DDY(): Text;
}

interface "LT IWC DD X" extends "LT IWC DD Y", "LT IWF DD A"
{
    procedure DDX(): Text;
}

codeunit 90371 "LT IWC Impl DD" implements "LT IWC DD X"
{
    procedure DDX(): Text
    begin
        exit('local x');
    end;

    procedure DDY(): Text
    begin
        exit('local y');
    end;

    procedure DDA(): Text
    begin
        exit('local a');
    end;
}

codeunit 90372 "LT IWC Impl S2" implements "LT IWF S2 FL"
{
    procedure S2FL(): Text
    begin
        exit('local fl');
    end;

    procedure S2A(): Text
    begin
        exit('local a');
    end;

    procedure S2B(): Text
    begin
        exit('local b');
    end;
}

codeunit 90373 "LT IWC Impl S22" implements "LT IWF S2 FM"
{
    procedure S2FM(): Text
    begin
        exit('local fm');
    end;

    procedure S2A(): Text
    begin
        exit('local a');
    end;

    procedure S2C(): Text
    begin
        exit('local c');
    end;
}

interface "LT IWC SB X" extends "LT IWF SB A", "LT IWF SB B"
{
    procedure SBX(): Text;
}

codeunit 90374 "LT IWC Impl SB" implements "LT IWC SB X"
{
    procedure SBX(): Text
    begin
        exit('local x');
    end;

    procedure SBA(): Text
    begin
        exit('local a');
    end;

    procedure SBB(): Text
    begin
        exit('local b');
    end;
}

codeunit 90375 "LT IWC Impl SB2" implements "LT IWF SB FL"
{
    procedure SBFL(): Text
    begin
        exit('local fl');
    end;

    procedure SBA(): Text
    begin
        exit('local a');
    end;

    procedure SBB(): Text
    begin
        exit('local b');
    end;
}

interface "LT IWC TY Other"
{
    procedure Other(): Text;
}

// Every type differs from the one of the same member in "LT IWF Types": another type or another object.
interface "LT IWC TY X" extends "LT IWF Types", "LT IWC TY Other"
{
    procedure WithOption(P: Integer): Text;
    procedure WithTextList(P: List of [Integer]): Text;
    procedure WithRecord(P: Record "LT IWC TY Row"): Text;
    procedure WithCodeunit(P: Codeunit "Probe Observer"): Text;
}

table 90377 "LT IWC TY Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }
}

codeunit 90377 "LT IWC Impl TY" implements "LT IWC TY X"
{
    procedure WithOption(P: Option): Text
    begin
        exit('option');
    end;

    procedure WithDateFormula(P: DateFormula): Text
    begin
        exit('dateformula');
    end;

    procedure WithRecordId(P: RecordId): Text
    begin
        exit('recordid');
    end;

    procedure WithInStream(P: InStream): Text
    begin
        exit('instream');
    end;

    procedure WithTextList(P: List of [Text]): Text
    begin
        exit('text list');
    end;

    procedure WithArray(P: array[3] of Integer): Text
    begin
        exit('array 3');
    end;

    procedure WithLength(P: Text[10]): Text
    begin
        exit('length 10');
    end;

    procedure WithRecord(P: Record "LT IWF Row"): Text
    begin
        exit('fixture row');
    end;

    procedure WithTemporary(P: Record "LT IWF Row" temporary): Text
    begin
        exit('temporary');
    end;

    procedure WithCodeunit(P: Codeunit "LT IWF Tool"): Text
    begin
        exit('fixture tool');
    end;

    procedure WithEnum(P: Enum "LT IWF Color"): Text
    begin
        exit('enum');
    end;

    procedure WithInterface(P: Interface "LT IWF T3 A"): Text
    begin
        exit('interface');
    end;

    procedure WithInterfaceList(P: List of [Interface "LT IWF T3 A"]): Text
    begin
        exit('interface list');
    end;

    procedure WithOption(P: Integer): Text
    begin
        exit('integer');
    end;

    procedure WithTextList(P: List of [Integer]): Text
    begin
        exit('integer list');
    end;

    procedure WithRecord(P: Record "LT IWC TY Row"): Text
    begin
        exit('local row');
    end;

    procedure WithCodeunit(P: Codeunit "Probe Observer"): Text
    begin
        exit('observer');
    end;

    procedure Other(): Text
    begin
        exit('other');
    end;
}

codeunit 90376 "LT IW CrossApp Wide Test"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    // CLAIM: an interface of the other app over three roots, implemented by a codeunit of this app, answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure ListOfThree_LocalCodeunit()
    var
        Impl: Codeunit "LT IWC Impl T3";
        FL: Interface "LT IWF T3 FL";
        A: Interface "LT IWF T3 A";
        B: Interface "LT IWF T3 B";
        C: Interface "LT IWF T3 C";
    begin
        Initialize();

        FL := Impl;
        Observer.Observe('fl fl', FL.T3FL());
        Observer.Observe('fl a', FL.T3A());
        Observer.Observe('fl b', FL.T3B());
        Observer.Observe('fl c', FL.T3C());
        A := FL;
        Observer.Observe('a var a', A.T3A());
        Observer.Observe('a is fl', Format(A is "LT IWF T3 FL"));
        B := FL;
        Observer.Observe('b var b', B.T3B());
        Observer.Observe('b is fl', Format(B is "LT IWF T3 FL"));
        C := FL;
        Observer.Observe('c var c', C.T3C());
        Observer.Observe('c is fl', Format(C is "LT IWF T3 FL"));
        Observer.Expect('fl fl', 'local fl');
        Observer.Expect('fl a', 'local a');
        Observer.Expect('fl b', 'local b');
        Observer.Expect('fl c', 'local c');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is fl', 'Yes');
        Observer.Expect('b var b', 'local b');
        Observer.Expect('b is fl', 'Yes');
        Observer.Expect('c var c', 'local c');
        Observer.Expect('c is fl', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: an interface of the other app over three roots, implemented by a codeunit of the other app, answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure ListOfThree_CodeunitOfOtherApp()
    var
        Impl: Codeunit "LT IWF Impl T3";
        FL: Interface "LT IWF T3 FL";
        A: Interface "LT IWF T3 A";
        B: Interface "LT IWF T3 B";
        C: Interface "LT IWF T3 C";
    begin
        Initialize();

        FL := Impl;
        Observer.Observe('fl fl', FL.T3FL());
        Observer.Observe('fl a', FL.T3A());
        Observer.Observe('fl b', FL.T3B());
        Observer.Observe('fl c', FL.T3C());
        A := FL;
        Observer.Observe('a var a', A.T3A());
        Observer.Observe('a is fl', Format(A is "LT IWF T3 FL"));
        B := FL;
        Observer.Observe('b var b', B.T3B());
        Observer.Observe('b is fl', Format(B is "LT IWF T3 FL"));
        C := FL;
        Observer.Observe('c var c', C.T3C());
        Observer.Observe('c is fl', Format(C is "LT IWF T3 FL"));
        Observer.Expect('fl fl', 'fixture fl');
        Observer.Expect('fl a', 'fixture a');
        Observer.Expect('fl b', 'fixture b');
        Observer.Expect('fl c', 'fixture c');
        Observer.Expect('a var a', 'fixture a');
        Observer.Expect('a is fl', 'Yes');
        Observer.Expect('b var b', 'fixture b');
        Observer.Expect('b is fl', 'Yes');
        Observer.Expect('c var c', 'fixture c');
        Observer.Expect('c is fl', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: an interface of the other app over three roots, implemented by an enum of the other app, answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure ListOfThree_EnumOfOtherApp()
    var
        Kind: Enum "LT IWF Kind T3";
        FL: Interface "LT IWF T3 FL";
        A: Interface "LT IWF T3 A";
        B: Interface "LT IWF T3 B";
        C: Interface "LT IWF T3 C";
    begin
        Initialize();

        FL := Kind::Plain;
        Observer.Observe('fl fl', FL.T3FL());
        Observer.Observe('fl a', FL.T3A());
        Observer.Observe('fl b', FL.T3B());
        Observer.Observe('fl c', FL.T3C());
        A := FL;
        Observer.Observe('a var a', A.T3A());
        Observer.Observe('a is fl', Format(A is "LT IWF T3 FL"));
        B := FL;
        Observer.Observe('b var b', B.T3B());
        Observer.Observe('b is fl', Format(B is "LT IWF T3 FL"));
        C := FL;
        Observer.Observe('c var c', C.T3C());
        Observer.Observe('c is fl', Format(C is "LT IWF T3 FL"));
        Observer.Expect('fl fl', 'fixture fl');
        Observer.Expect('fl a', 'fixture a');
        Observer.Expect('fl b', 'fixture b');
        Observer.Expect('fl c', 'fixture c');
        Observer.Expect('a var a', 'fixture a');
        Observer.Expect('a is fl', 'Yes');
        Observer.Expect('b var b', 'fixture b');
        Observer.Expect('b is fl', 'Yes');
        Observer.Expect('c var c', 'fixture c');
        Observer.Expect('c is fl', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: an interface of the other app over twelve roots, implemented by a codeunit of this app, answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure ListOfTwelve_LocalCodeunit()
    var
        Impl: Codeunit "LT IWC Impl T12";
        FL: Interface "LT IWF T12 FL";
        R1: Interface "LT IWF T12 R1";
        R2: Interface "LT IWF T12 R2";
        R3: Interface "LT IWF T12 R3";
        R4: Interface "LT IWF T12 R4";
        R5: Interface "LT IWF T12 R5";
        R6: Interface "LT IWF T12 R6";
        R7: Interface "LT IWF T12 R7";
        R8: Interface "LT IWF T12 R8";
        R9: Interface "LT IWF T12 R9";
        R10: Interface "LT IWF T12 R10";
        R11: Interface "LT IWF T12 R11";
        R12: Interface "LT IWF T12 R12";
    begin
        Initialize();

        FL := Impl;
        Observer.Observe('fl fl', FL.T12FL());
        Observer.Observe('fl r1', FL.T12R1());
        Observer.Observe('fl r2', FL.T12R2());
        Observer.Observe('fl r3', FL.T12R3());
        Observer.Observe('fl r4', FL.T12R4());
        Observer.Observe('fl r5', FL.T12R5());
        Observer.Observe('fl r6', FL.T12R6());
        Observer.Observe('fl r7', FL.T12R7());
        Observer.Observe('fl r8', FL.T12R8());
        Observer.Observe('fl r9', FL.T12R9());
        Observer.Observe('fl r10', FL.T12R10());
        Observer.Observe('fl r11', FL.T12R11());
        Observer.Observe('fl r12', FL.T12R12());
        R1 := FL;
        Observer.Observe('r1 var r1', R1.T12R1());
        Observer.Observe('r1 is fl', Format(R1 is "LT IWF T12 FL"));
        R2 := FL;
        Observer.Observe('r2 var r2', R2.T12R2());
        Observer.Observe('r2 is fl', Format(R2 is "LT IWF T12 FL"));
        R3 := FL;
        Observer.Observe('r3 var r3', R3.T12R3());
        Observer.Observe('r3 is fl', Format(R3 is "LT IWF T12 FL"));
        R4 := FL;
        Observer.Observe('r4 var r4', R4.T12R4());
        Observer.Observe('r4 is fl', Format(R4 is "LT IWF T12 FL"));
        R5 := FL;
        Observer.Observe('r5 var r5', R5.T12R5());
        Observer.Observe('r5 is fl', Format(R5 is "LT IWF T12 FL"));
        R6 := FL;
        Observer.Observe('r6 var r6', R6.T12R6());
        Observer.Observe('r6 is fl', Format(R6 is "LT IWF T12 FL"));
        R7 := FL;
        Observer.Observe('r7 var r7', R7.T12R7());
        Observer.Observe('r7 is fl', Format(R7 is "LT IWF T12 FL"));
        R8 := FL;
        Observer.Observe('r8 var r8', R8.T12R8());
        Observer.Observe('r8 is fl', Format(R8 is "LT IWF T12 FL"));
        R9 := FL;
        Observer.Observe('r9 var r9', R9.T12R9());
        Observer.Observe('r9 is fl', Format(R9 is "LT IWF T12 FL"));
        R10 := FL;
        Observer.Observe('r10 var r10', R10.T12R10());
        Observer.Observe('r10 is fl', Format(R10 is "LT IWF T12 FL"));
        R11 := FL;
        Observer.Observe('r11 var r11', R11.T12R11());
        Observer.Observe('r11 is fl', Format(R11 is "LT IWF T12 FL"));
        R12 := FL;
        Observer.Observe('r12 var r12', R12.T12R12());
        Observer.Observe('r12 is fl', Format(R12 is "LT IWF T12 FL"));
        Observer.Expect('fl fl', 'local fl');
        Observer.Expect('fl r1', 'local r1');
        Observer.Expect('fl r2', 'local r2');
        Observer.Expect('fl r3', 'local r3');
        Observer.Expect('fl r4', 'local r4');
        Observer.Expect('fl r5', 'local r5');
        Observer.Expect('fl r6', 'local r6');
        Observer.Expect('fl r7', 'local r7');
        Observer.Expect('fl r8', 'local r8');
        Observer.Expect('fl r9', 'local r9');
        Observer.Expect('fl r10', 'local r10');
        Observer.Expect('fl r11', 'local r11');
        Observer.Expect('fl r12', 'local r12');
        Observer.Expect('r1 var r1', 'local r1');
        Observer.Expect('r1 is fl', 'Yes');
        Observer.Expect('r2 var r2', 'local r2');
        Observer.Expect('r2 is fl', 'Yes');
        Observer.Expect('r3 var r3', 'local r3');
        Observer.Expect('r3 is fl', 'Yes');
        Observer.Expect('r4 var r4', 'local r4');
        Observer.Expect('r4 is fl', 'Yes');
        Observer.Expect('r5 var r5', 'local r5');
        Observer.Expect('r5 is fl', 'Yes');
        Observer.Expect('r6 var r6', 'local r6');
        Observer.Expect('r6 is fl', 'Yes');
        Observer.Expect('r7 var r7', 'local r7');
        Observer.Expect('r7 is fl', 'Yes');
        Observer.Expect('r8 var r8', 'local r8');
        Observer.Expect('r8 is fl', 'Yes');
        Observer.Expect('r9 var r9', 'local r9');
        Observer.Expect('r9 is fl', 'Yes');
        Observer.Expect('r10 var r10', 'local r10');
        Observer.Expect('r10 is fl', 'Yes');
        Observer.Expect('r11 var r11', 'local r11');
        Observer.Expect('r11 is fl', 'Yes');
        Observer.Expect('r12 var r12', 'local r12');
        Observer.Expect('r12 is fl', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: an interface of the other app over twelve roots, implemented by a codeunit of the other app, answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure ListOfTwelve_CodeunitOfOtherApp()
    var
        Impl: Codeunit "LT IWF Impl T12";
        FL: Interface "LT IWF T12 FL";
        R1: Interface "LT IWF T12 R1";
        R2: Interface "LT IWF T12 R2";
        R3: Interface "LT IWF T12 R3";
        R4: Interface "LT IWF T12 R4";
        R5: Interface "LT IWF T12 R5";
        R6: Interface "LT IWF T12 R6";
        R7: Interface "LT IWF T12 R7";
        R8: Interface "LT IWF T12 R8";
        R9: Interface "LT IWF T12 R9";
        R10: Interface "LT IWF T12 R10";
        R11: Interface "LT IWF T12 R11";
        R12: Interface "LT IWF T12 R12";
    begin
        Initialize();

        FL := Impl;
        Observer.Observe('fl fl', FL.T12FL());
        Observer.Observe('fl r1', FL.T12R1());
        Observer.Observe('fl r2', FL.T12R2());
        Observer.Observe('fl r3', FL.T12R3());
        Observer.Observe('fl r4', FL.T12R4());
        Observer.Observe('fl r5', FL.T12R5());
        Observer.Observe('fl r6', FL.T12R6());
        Observer.Observe('fl r7', FL.T12R7());
        Observer.Observe('fl r8', FL.T12R8());
        Observer.Observe('fl r9', FL.T12R9());
        Observer.Observe('fl r10', FL.T12R10());
        Observer.Observe('fl r11', FL.T12R11());
        Observer.Observe('fl r12', FL.T12R12());
        R1 := FL;
        Observer.Observe('r1 var r1', R1.T12R1());
        Observer.Observe('r1 is fl', Format(R1 is "LT IWF T12 FL"));
        R2 := FL;
        Observer.Observe('r2 var r2', R2.T12R2());
        Observer.Observe('r2 is fl', Format(R2 is "LT IWF T12 FL"));
        R3 := FL;
        Observer.Observe('r3 var r3', R3.T12R3());
        Observer.Observe('r3 is fl', Format(R3 is "LT IWF T12 FL"));
        R4 := FL;
        Observer.Observe('r4 var r4', R4.T12R4());
        Observer.Observe('r4 is fl', Format(R4 is "LT IWF T12 FL"));
        R5 := FL;
        Observer.Observe('r5 var r5', R5.T12R5());
        Observer.Observe('r5 is fl', Format(R5 is "LT IWF T12 FL"));
        R6 := FL;
        Observer.Observe('r6 var r6', R6.T12R6());
        Observer.Observe('r6 is fl', Format(R6 is "LT IWF T12 FL"));
        R7 := FL;
        Observer.Observe('r7 var r7', R7.T12R7());
        Observer.Observe('r7 is fl', Format(R7 is "LT IWF T12 FL"));
        R8 := FL;
        Observer.Observe('r8 var r8', R8.T12R8());
        Observer.Observe('r8 is fl', Format(R8 is "LT IWF T12 FL"));
        R9 := FL;
        Observer.Observe('r9 var r9', R9.T12R9());
        Observer.Observe('r9 is fl', Format(R9 is "LT IWF T12 FL"));
        R10 := FL;
        Observer.Observe('r10 var r10', R10.T12R10());
        Observer.Observe('r10 is fl', Format(R10 is "LT IWF T12 FL"));
        R11 := FL;
        Observer.Observe('r11 var r11', R11.T12R11());
        Observer.Observe('r11 is fl', Format(R11 is "LT IWF T12 FL"));
        R12 := FL;
        Observer.Observe('r12 var r12', R12.T12R12());
        Observer.Observe('r12 is fl', Format(R12 is "LT IWF T12 FL"));
        Observer.Expect('fl fl', 'fixture fl');
        Observer.Expect('fl r1', 'fixture r1');
        Observer.Expect('fl r2', 'fixture r2');
        Observer.Expect('fl r3', 'fixture r3');
        Observer.Expect('fl r4', 'fixture r4');
        Observer.Expect('fl r5', 'fixture r5');
        Observer.Expect('fl r6', 'fixture r6');
        Observer.Expect('fl r7', 'fixture r7');
        Observer.Expect('fl r8', 'fixture r8');
        Observer.Expect('fl r9', 'fixture r9');
        Observer.Expect('fl r10', 'fixture r10');
        Observer.Expect('fl r11', 'fixture r11');
        Observer.Expect('fl r12', 'fixture r12');
        Observer.Expect('r1 var r1', 'fixture r1');
        Observer.Expect('r1 is fl', 'Yes');
        Observer.Expect('r2 var r2', 'fixture r2');
        Observer.Expect('r2 is fl', 'Yes');
        Observer.Expect('r3 var r3', 'fixture r3');
        Observer.Expect('r3 is fl', 'Yes');
        Observer.Expect('r4 var r4', 'fixture r4');
        Observer.Expect('r4 is fl', 'Yes');
        Observer.Expect('r5 var r5', 'fixture r5');
        Observer.Expect('r5 is fl', 'Yes');
        Observer.Expect('r6 var r6', 'fixture r6');
        Observer.Expect('r6 is fl', 'Yes');
        Observer.Expect('r7 var r7', 'fixture r7');
        Observer.Expect('r7 is fl', 'Yes');
        Observer.Expect('r8 var r8', 'fixture r8');
        Observer.Expect('r8 is fl', 'Yes');
        Observer.Expect('r9 var r9', 'fixture r9');
        Observer.Expect('r9 is fl', 'Yes');
        Observer.Expect('r10 var r10', 'fixture r10');
        Observer.Expect('r10 is fl', 'Yes');
        Observer.Expect('r11 var r11', 'fixture r11');
        Observer.Expect('r11 is fl', 'Yes');
        Observer.Expect('r12 var r12', 'fixture r12');
        Observer.Expect('r12 is fl', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a local interface whose only base is a list of three roots of the other app answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure LocalExtendsListOfThree()
    var
        Impl: Codeunit "LT IWC Impl E3";
        Y: Interface "LT IWC E3 Y";
        FL: Interface "LT IWF E3 FL";
        A: Interface "LT IWF E3 A";
        B: Interface "LT IWF E3 B";
        C: Interface "LT IWF E3 C";
    begin
        Initialize();

        Y := Impl;
        Observer.Observe('y y', Y.E3Y());
        Observer.Observe('y fl', Y.E3FL());
        Observer.Observe('y a', Y.E3A());
        Observer.Observe('y b', Y.E3B());
        Observer.Observe('y c', Y.E3C());
        FL := Y;
        Observer.Observe('fl var fl', FL.E3FL());
        Observer.Observe('fl var a', FL.E3A());
        Observer.Observe('fl var b', FL.E3B());
        Observer.Observe('fl var c', FL.E3C());
        Observer.Observe('fl is y', Format(FL is "LT IWC E3 Y"));
        A := Y;
        Observer.Observe('a var a', A.E3A());
        Observer.Observe('a is y', Format(A is "LT IWC E3 Y"));
        B := Y;
        Observer.Observe('b var b', B.E3B());
        Observer.Observe('b is y', Format(B is "LT IWC E3 Y"));
        C := Y;
        Observer.Observe('c var c', C.E3C());
        Observer.Observe('c is y', Format(C is "LT IWC E3 Y"));
        Observer.Expect('y y', 'local y');
        Observer.Expect('y fl', 'local fl');
        Observer.Expect('y a', 'local a');
        Observer.Expect('y b', 'local b');
        Observer.Expect('y c', 'local c');
        Observer.Expect('fl var fl', 'local fl');
        Observer.Expect('fl var a', 'local a');
        Observer.Expect('fl var b', 'local b');
        Observer.Expect('fl var c', 'local c');
        Observer.Expect('fl is y', 'Yes');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is y', 'Yes');
        Observer.Expect('b var b', 'local b');
        Observer.Expect('b is y', 'Yes');
        Observer.Expect('c var c', 'local c');
        Observer.Expect('c is y', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a local list of a list of the other app, then a local root answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure ListOfOtherApp_BesideLocalBase()
    var
        Impl: Codeunit "LT IWC Impl BL";
        X: Interface "LT IWC BL X";
        FL: Interface "LT IWF BL FL";
        A: Interface "LT IWF BL A";
        B: Interface "LT IWF BL B";
        L: Interface "LT IWC BL L";
    begin
        Initialize();

        X := Impl;
        Observer.Observe('x x', X.BLX());
        Observer.Observe('x fl', X.BLFL());
        Observer.Observe('x a', X.BLA());
        Observer.Observe('x b', X.BLB());
        Observer.Observe('x l', X.BLL());
        FL := X;
        Observer.Observe('fl var fl', FL.BLFL());
        Observer.Observe('fl var a', FL.BLA());
        Observer.Observe('fl var b', FL.BLB());
        Observer.Observe('fl is x', Format(FL is "LT IWC BL X"));
        A := X;
        Observer.Observe('a var a', A.BLA());
        Observer.Observe('a is x', Format(A is "LT IWC BL X"));
        B := X;
        Observer.Observe('b var b', B.BLB());
        Observer.Observe('b is x', Format(B is "LT IWC BL X"));
        L := X;
        Observer.Observe('l var l', L.BLL());
        Observer.Observe('l is x', Format(L is "LT IWC BL X"));
        Observer.Expect('x x', 'local x');
        Observer.Expect('x fl', 'local fl');
        Observer.Expect('x a', 'local a');
        Observer.Expect('x b', 'local b');
        Observer.Expect('x l', 'local l');
        Observer.Expect('fl var fl', 'local fl');
        Observer.Expect('fl var a', 'local a');
        Observer.Expect('fl var b', 'local b');
        Observer.Expect('fl is x', 'Yes');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is x', 'Yes');
        Observer.Expect('b var b', 'local b');
        Observer.Expect('b is x', 'Yes');
        Observer.Expect('l var l', 'local l');
        Observer.Expect('l is x', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a local list of a local root, then a list of the other app answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure LocalBase_BesideListOfOtherApp()
    var
        Impl: Codeunit "LT IWC Impl LB";
        X: Interface "LT IWC LB X";
        L: Interface "LT IWC LB L";
        FL: Interface "LT IWF LB FL";
        A: Interface "LT IWF LB A";
        B: Interface "LT IWF LB B";
    begin
        Initialize();

        X := Impl;
        Observer.Observe('x x', X.LBX());
        Observer.Observe('x l', X.LBL());
        Observer.Observe('x fl', X.LBFL());
        Observer.Observe('x a', X.LBA());
        Observer.Observe('x b', X.LBB());
        L := X;
        Observer.Observe('l var l', L.LBL());
        Observer.Observe('l is x', Format(L is "LT IWC LB X"));
        FL := X;
        Observer.Observe('fl var fl', FL.LBFL());
        Observer.Observe('fl var a', FL.LBA());
        Observer.Observe('fl var b', FL.LBB());
        Observer.Observe('fl is x', Format(FL is "LT IWC LB X"));
        A := X;
        Observer.Observe('a var a', A.LBA());
        Observer.Observe('a is x', Format(A is "LT IWC LB X"));
        B := X;
        Observer.Observe('b var b', B.LBB());
        Observer.Observe('b is x', Format(B is "LT IWC LB X"));
        Observer.Expect('x x', 'local x');
        Observer.Expect('x l', 'local l');
        Observer.Expect('x fl', 'local fl');
        Observer.Expect('x a', 'local a');
        Observer.Expect('x b', 'local b');
        Observer.Expect('l var l', 'local l');
        Observer.Expect('l is x', 'Yes');
        Observer.Expect('fl var fl', 'local fl');
        Observer.Expect('fl var a', 'local a');
        Observer.Expect('fl var b', 'local b');
        Observer.Expect('fl is x', 'Yes');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is x', 'Yes');
        Observer.Expect('b var b', 'local b');
        Observer.Expect('b is x', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a local list of a local root and a local interface over a list of the other app answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure LocalInterfaceOverListOfOtherApp_BesideLocalBase()
    var
        Impl: Codeunit "LT IWC Impl WR";
        X: Interface "LT IWC WR X";
        Y: Interface "LT IWC WR Y";
        FL: Interface "LT IWF WR FL";
        A: Interface "LT IWF WR A";
        B: Interface "LT IWF WR B";
        L: Interface "LT IWC WR L";
    begin
        Initialize();

        X := Impl;
        Observer.Observe('x x', X.WRX());
        Observer.Observe('x y', X.WRY());
        Observer.Observe('x fl', X.WRFL());
        Observer.Observe('x a', X.WRA());
        Observer.Observe('x b', X.WRB());
        Observer.Observe('x l', X.WRL());
        Y := X;
        Observer.Observe('y var y', Y.WRY());
        Observer.Observe('y var fl', Y.WRFL());
        Observer.Observe('y var a', Y.WRA());
        Observer.Observe('y var b', Y.WRB());
        Observer.Observe('y is x', Format(Y is "LT IWC WR X"));
        FL := X;
        Observer.Observe('fl var fl', FL.WRFL());
        Observer.Observe('fl var a', FL.WRA());
        Observer.Observe('fl var b', FL.WRB());
        Observer.Observe('fl is x', Format(FL is "LT IWC WR X"));
        A := X;
        Observer.Observe('a var a', A.WRA());
        Observer.Observe('a is x', Format(A is "LT IWC WR X"));
        B := X;
        Observer.Observe('b var b', B.WRB());
        Observer.Observe('b is x', Format(B is "LT IWC WR X"));
        L := X;
        Observer.Observe('l var l', L.WRL());
        Observer.Observe('l is x', Format(L is "LT IWC WR X"));
        Observer.Expect('x x', 'local x');
        Observer.Expect('x y', 'local y');
        Observer.Expect('x fl', 'local fl');
        Observer.Expect('x a', 'local a');
        Observer.Expect('x b', 'local b');
        Observer.Expect('x l', 'local l');
        Observer.Expect('y var y', 'local y');
        Observer.Expect('y var fl', 'local fl');
        Observer.Expect('y var a', 'local a');
        Observer.Expect('y var b', 'local b');
        Observer.Expect('y is x', 'Yes');
        Observer.Expect('fl var fl', 'local fl');
        Observer.Expect('fl var a', 'local a');
        Observer.Expect('fl var b', 'local b');
        Observer.Expect('fl is x', 'Yes');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is x', 'Yes');
        Observer.Expect('b var b', 'local b');
        Observer.Expect('b is x', 'Yes');
        Observer.Expect('l var l', 'local l');
        Observer.Expect('l is x', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a local list of a list of the other app and a third root of that app answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure ListOfOtherApp_BesideRootOfOtherApp()
    var
        Impl: Codeunit "LT IWC Impl BR";
        X: Interface "LT IWC BR X";
        FL: Interface "LT IWF BR FL";
        A: Interface "LT IWF BR A";
        B: Interface "LT IWF BR B";
        C: Interface "LT IWF BR C";
    begin
        Initialize();

        X := Impl;
        Observer.Observe('x x', X.BRX());
        Observer.Observe('x fl', X.BRFL());
        Observer.Observe('x a', X.BRA());
        Observer.Observe('x b', X.BRB());
        Observer.Observe('x c', X.BRC());
        FL := X;
        Observer.Observe('fl var fl', FL.BRFL());
        Observer.Observe('fl var a', FL.BRA());
        Observer.Observe('fl var b', FL.BRB());
        Observer.Observe('fl is x', Format(FL is "LT IWC BR X"));
        A := X;
        Observer.Observe('a var a', A.BRA());
        Observer.Observe('a is x', Format(A is "LT IWC BR X"));
        B := X;
        Observer.Observe('b var b', B.BRB());
        Observer.Observe('b is x', Format(B is "LT IWC BR X"));
        C := X;
        Observer.Observe('c var c', C.BRC());
        Observer.Observe('c is x', Format(C is "LT IWC BR X"));
        Observer.Expect('x x', 'local x');
        Observer.Expect('x fl', 'local fl');
        Observer.Expect('x a', 'local a');
        Observer.Expect('x b', 'local b');
        Observer.Expect('x c', 'local c');
        Observer.Expect('fl var fl', 'local fl');
        Observer.Expect('fl var a', 'local a');
        Observer.Expect('fl var b', 'local b');
        Observer.Expect('fl is x', 'Yes');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is x', 'Yes');
        Observer.Expect('b var b', 'local b');
        Observer.Expect('b is x', 'Yes');
        Observer.Expect('c var c', 'local c');
        Observer.Expect('c is x', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a local list of a list of the other app and one of the roots of that list answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure ListOfOtherApp_BesideItsOwnRoot()
    var
        Impl: Codeunit "LT IWC Impl OR";
        X: Interface "LT IWC OR X";
        FL: Interface "LT IWF OR FL";
        A: Interface "LT IWF OR A";
        B: Interface "LT IWF OR B";
    begin
        Initialize();

        X := Impl;
        Observer.Observe('x x', X.ORX());
        Observer.Observe('x fl', X.ORFL());
        Observer.Observe('x a', X.ORA());
        Observer.Observe('x b', X.ORB());
        FL := X;
        Observer.Observe('fl var fl', FL.ORFL());
        Observer.Observe('fl var a', FL.ORA());
        Observer.Observe('fl var b', FL.ORB());
        Observer.Observe('fl is x', Format(FL is "LT IWC OR X"));
        A := X;
        Observer.Observe('a var a', A.ORA());
        Observer.Observe('a is x', Format(A is "LT IWC OR X"));
        B := X;
        Observer.Observe('b var b', B.ORB());
        Observer.Observe('b is x', Format(B is "LT IWC OR X"));
        Observer.Expect('x x', 'local x');
        Observer.Expect('x fl', 'local fl');
        Observer.Expect('x a', 'local a');
        Observer.Expect('x b', 'local b');
        Observer.Expect('fl var fl', 'local fl');
        Observer.Expect('fl var a', 'local a');
        Observer.Expect('fl var b', 'local b');
        Observer.Expect('fl is x', 'Yes');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is x', 'Yes');
        Observer.Expect('b var b', 'local b');
        Observer.Expect('b is x', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a local list of a list of the other app and a local list answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure ListOfOtherApp_BesideLocalList()
    var
        Impl: Codeunit "LT IWC Impl LL";
        X: Interface "LT IWC LL X";
        FL: Interface "LT IWF LL FL";
        A: Interface "LT IWF LL A";
        B: Interface "LT IWF LL B";
        K: Interface "LT IWC LL K";
        L: Interface "LT IWC LL L";
        M: Interface "LT IWC LL M";
    begin
        Initialize();

        X := Impl;
        Observer.Observe('x x', X.LLX());
        Observer.Observe('x fl', X.LLFL());
        Observer.Observe('x a', X.LLA());
        Observer.Observe('x b', X.LLB());
        Observer.Observe('x k', X.LLK());
        Observer.Observe('x l', X.LLL());
        Observer.Observe('x m', X.LLM());
        FL := X;
        Observer.Observe('fl var fl', FL.LLFL());
        Observer.Observe('fl var a', FL.LLA());
        Observer.Observe('fl var b', FL.LLB());
        Observer.Observe('fl is x', Format(FL is "LT IWC LL X"));
        A := X;
        Observer.Observe('a var a', A.LLA());
        Observer.Observe('a is x', Format(A is "LT IWC LL X"));
        B := X;
        Observer.Observe('b var b', B.LLB());
        Observer.Observe('b is x', Format(B is "LT IWC LL X"));
        K := X;
        Observer.Observe('k var k', K.LLK());
        Observer.Observe('k var l', K.LLL());
        Observer.Observe('k var m', K.LLM());
        Observer.Observe('k is x', Format(K is "LT IWC LL X"));
        L := X;
        Observer.Observe('l var l', L.LLL());
        Observer.Observe('l is x', Format(L is "LT IWC LL X"));
        M := X;
        Observer.Observe('m var m', M.LLM());
        Observer.Observe('m is x', Format(M is "LT IWC LL X"));
        Observer.Expect('x x', 'local x');
        Observer.Expect('x fl', 'local fl');
        Observer.Expect('x a', 'local a');
        Observer.Expect('x b', 'local b');
        Observer.Expect('x k', 'local k');
        Observer.Expect('x l', 'local l');
        Observer.Expect('x m', 'local m');
        Observer.Expect('fl var fl', 'local fl');
        Observer.Expect('fl var a', 'local a');
        Observer.Expect('fl var b', 'local b');
        Observer.Expect('fl is x', 'Yes');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is x', 'Yes');
        Observer.Expect('b var b', 'local b');
        Observer.Expect('b is x', 'Yes');
        Observer.Expect('k var k', 'local k');
        Observer.Expect('k var l', 'local l');
        Observer.Expect('k var m', 'local m');
        Observer.Expect('k is x', 'Yes');
        Observer.Expect('l var l', 'local l');
        Observer.Expect('l is x', 'Yes');
        Observer.Expect('m var m', 'local m');
        Observer.Expect('m is x', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a local list of two lists of the other app without a common root answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure TwoListsOfOtherApp()
    var
        Impl: Codeunit "LT IWC Impl TL";
        X: Interface "LT IWC TL X";
        FL: Interface "LT IWF TL FL";
        A: Interface "LT IWF TL A";
        B: Interface "LT IWF TL B";
        FM: Interface "LT IWF TL FM";
        C: Interface "LT IWF TL C";
        D: Interface "LT IWF TL D";
    begin
        Initialize();

        X := Impl;
        Observer.Observe('x x', X.TLX());
        Observer.Observe('x fl', X.TLFL());
        Observer.Observe('x a', X.TLA());
        Observer.Observe('x b', X.TLB());
        Observer.Observe('x fm', X.TLFM());
        Observer.Observe('x c', X.TLC());
        Observer.Observe('x d', X.TLD());
        FL := X;
        Observer.Observe('fl var fl', FL.TLFL());
        Observer.Observe('fl var a', FL.TLA());
        Observer.Observe('fl var b', FL.TLB());
        Observer.Observe('fl is x', Format(FL is "LT IWC TL X"));
        A := X;
        Observer.Observe('a var a', A.TLA());
        Observer.Observe('a is x', Format(A is "LT IWC TL X"));
        B := X;
        Observer.Observe('b var b', B.TLB());
        Observer.Observe('b is x', Format(B is "LT IWC TL X"));
        FM := X;
        Observer.Observe('fm var fm', FM.TLFM());
        Observer.Observe('fm var c', FM.TLC());
        Observer.Observe('fm var d', FM.TLD());
        Observer.Observe('fm is x', Format(FM is "LT IWC TL X"));
        C := X;
        Observer.Observe('c var c', C.TLC());
        Observer.Observe('c is x', Format(C is "LT IWC TL X"));
        D := X;
        Observer.Observe('d var d', D.TLD());
        Observer.Observe('d is x', Format(D is "LT IWC TL X"));
        Observer.Expect('x x', 'local x');
        Observer.Expect('x fl', 'local fl');
        Observer.Expect('x a', 'local a');
        Observer.Expect('x b', 'local b');
        Observer.Expect('x fm', 'local fm');
        Observer.Expect('x c', 'local c');
        Observer.Expect('x d', 'local d');
        Observer.Expect('fl var fl', 'local fl');
        Observer.Expect('fl var a', 'local a');
        Observer.Expect('fl var b', 'local b');
        Observer.Expect('fl is x', 'Yes');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is x', 'Yes');
        Observer.Expect('b var b', 'local b');
        Observer.Expect('b is x', 'Yes');
        Observer.Expect('fm var fm', 'local fm');
        Observer.Expect('fm var c', 'local c');
        Observer.Expect('fm var d', 'local d');
        Observer.Expect('fm is x', 'Yes');
        Observer.Expect('c var c', 'local c');
        Observer.Expect('c is x', 'Yes');
        Observer.Expect('d var d', 'local d');
        Observer.Expect('d is x', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a local list of two lists of the other app with one root in both answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure TwoListsOfOtherApp_OneRootInBoth()
    var
        Impl: Codeunit "LT IWC Impl SR";
        X: Interface "LT IWC SR X";
        FL: Interface "LT IWF SR FL";
        A: Interface "LT IWF SR A";
        B: Interface "LT IWF SR B";
        FM: Interface "LT IWF SR FM";
        C: Interface "LT IWF SR C";
    begin
        Initialize();

        X := Impl;
        Observer.Observe('x x', X.SRX());
        Observer.Observe('x fl', X.SRFL());
        Observer.Observe('x a', X.SRA());
        Observer.Observe('x b', X.SRB());
        Observer.Observe('x fm', X.SRFM());
        Observer.Observe('x c', X.SRC());
        FL := X;
        Observer.Observe('fl var fl', FL.SRFL());
        Observer.Observe('fl var a', FL.SRA());
        Observer.Observe('fl var b', FL.SRB());
        Observer.Observe('fl is x', Format(FL is "LT IWC SR X"));
        A := X;
        Observer.Observe('a var a', A.SRA());
        Observer.Observe('a is x', Format(A is "LT IWC SR X"));
        B := X;
        Observer.Observe('b var b', B.SRB());
        Observer.Observe('b is x', Format(B is "LT IWC SR X"));
        FM := X;
        Observer.Observe('fm var fm', FM.SRFM());
        Observer.Observe('fm var a', FM.SRA());
        Observer.Observe('fm var c', FM.SRC());
        Observer.Observe('fm is x', Format(FM is "LT IWC SR X"));
        C := X;
        Observer.Observe('c var c', C.SRC());
        Observer.Observe('c is x', Format(C is "LT IWC SR X"));
        Observer.Expect('x x', 'local x');
        Observer.Expect('x fl', 'local fl');
        Observer.Expect('x a', 'local a');
        Observer.Expect('x b', 'local b');
        Observer.Expect('x fm', 'local fm');
        Observer.Expect('x c', 'local c');
        Observer.Expect('fl var fl', 'local fl');
        Observer.Expect('fl var a', 'local a');
        Observer.Expect('fl var b', 'local b');
        Observer.Expect('fl is x', 'Yes');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is x', 'Yes');
        Observer.Expect('b var b', 'local b');
        Observer.Expect('b is x', 'Yes');
        Observer.Expect('fm var fm', 'local fm');
        Observer.Expect('fm var a', 'local a');
        Observer.Expect('fm var c', 'local c');
        Observer.Expect('fm is x', 'Yes');
        Observer.Expect('c var c', 'local c');
        Observer.Expect('c is x', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a local list of a list of the other app, a local root and a root of the other app answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure ListOfOtherApp_LocalBase_RootOfOtherApp()
    var
        Impl: Codeunit "LT IWC Impl TB";
        X: Interface "LT IWC TB X";
        FL: Interface "LT IWF TB FL";
        A: Interface "LT IWF TB A";
        B: Interface "LT IWF TB B";
        L: Interface "LT IWC TB L";
        C: Interface "LT IWF TB C";
    begin
        Initialize();

        X := Impl;
        Observer.Observe('x x', X.TBX());
        Observer.Observe('x fl', X.TBFL());
        Observer.Observe('x a', X.TBA());
        Observer.Observe('x b', X.TBB());
        Observer.Observe('x l', X.TBL());
        Observer.Observe('x c', X.TBC());
        FL := X;
        Observer.Observe('fl var fl', FL.TBFL());
        Observer.Observe('fl var a', FL.TBA());
        Observer.Observe('fl var b', FL.TBB());
        Observer.Observe('fl is x', Format(FL is "LT IWC TB X"));
        A := X;
        Observer.Observe('a var a', A.TBA());
        Observer.Observe('a is x', Format(A is "LT IWC TB X"));
        B := X;
        Observer.Observe('b var b', B.TBB());
        Observer.Observe('b is x', Format(B is "LT IWC TB X"));
        L := X;
        Observer.Observe('l var l', L.TBL());
        Observer.Observe('l is x', Format(L is "LT IWC TB X"));
        C := X;
        Observer.Observe('c var c', C.TBC());
        Observer.Observe('c is x', Format(C is "LT IWC TB X"));
        Observer.Expect('x x', 'local x');
        Observer.Expect('x fl', 'local fl');
        Observer.Expect('x a', 'local a');
        Observer.Expect('x b', 'local b');
        Observer.Expect('x l', 'local l');
        Observer.Expect('x c', 'local c');
        Observer.Expect('fl var fl', 'local fl');
        Observer.Expect('fl var a', 'local a');
        Observer.Expect('fl var b', 'local b');
        Observer.Expect('fl is x', 'Yes');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is x', 'Yes');
        Observer.Expect('b var b', 'local b');
        Observer.Expect('b is x', 'Yes');
        Observer.Expect('l var l', 'local l');
        Observer.Expect('l is x', 'Yes');
        Observer.Expect('c var c', 'local c');
        Observer.Expect('c is x', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a local list of a local root and an interface of the other app whose only base is a list answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure ChainOfOtherApp_BesideLocalBase()
    var
        Impl: Codeunit "LT IWC Impl CB";
        X: Interface "LT IWC CB X";
        FC: Interface "LT IWF CB FC";
        FL: Interface "LT IWF CB FL";
        A: Interface "LT IWF CB A";
        B: Interface "LT IWF CB B";
        L: Interface "LT IWC CB L";
    begin
        Initialize();

        X := Impl;
        Observer.Observe('x x', X.CBX());
        Observer.Observe('x fc', X.CBFC());
        Observer.Observe('x fl', X.CBFL());
        Observer.Observe('x a', X.CBA());
        Observer.Observe('x b', X.CBB());
        Observer.Observe('x l', X.CBL());
        FC := X;
        Observer.Observe('fc var fc', FC.CBFC());
        Observer.Observe('fc var fl', FC.CBFL());
        Observer.Observe('fc var a', FC.CBA());
        Observer.Observe('fc var b', FC.CBB());
        Observer.Observe('fc is x', Format(FC is "LT IWC CB X"));
        FL := X;
        Observer.Observe('fl var fl', FL.CBFL());
        Observer.Observe('fl var a', FL.CBA());
        Observer.Observe('fl var b', FL.CBB());
        Observer.Observe('fl is x', Format(FL is "LT IWC CB X"));
        A := X;
        Observer.Observe('a var a', A.CBA());
        Observer.Observe('a is x', Format(A is "LT IWC CB X"));
        B := X;
        Observer.Observe('b var b', B.CBB());
        Observer.Observe('b is x', Format(B is "LT IWC CB X"));
        L := X;
        Observer.Observe('l var l', L.CBL());
        Observer.Observe('l is x', Format(L is "LT IWC CB X"));
        Observer.Expect('x x', 'local x');
        Observer.Expect('x fc', 'local fc');
        Observer.Expect('x fl', 'local fl');
        Observer.Expect('x a', 'local a');
        Observer.Expect('x b', 'local b');
        Observer.Expect('x l', 'local l');
        Observer.Expect('fc var fc', 'local fc');
        Observer.Expect('fc var fl', 'local fl');
        Observer.Expect('fc var a', 'local a');
        Observer.Expect('fc var b', 'local b');
        Observer.Expect('fc is x', 'Yes');
        Observer.Expect('fl var fl', 'local fl');
        Observer.Expect('fl var a', 'local a');
        Observer.Expect('fl var b', 'local b');
        Observer.Expect('fl is x', 'Yes');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is x', 'Yes');
        Observer.Expect('b var b', 'local b');
        Observer.Expect('b is x', 'Yes');
        Observer.Expect('l var l', 'local l');
        Observer.Expect('l is x', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a local list of a local root and an interface of the other app whose only base is a root answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure OneBaseInterfaceOfOtherApp_BesideLocalBase()
    var
        Impl: Codeunit "LT IWC Impl OB";
        X: Interface "LT IWC OB X";
        FO: Interface "LT IWF OB FO";
        A: Interface "LT IWF OB A";
        L: Interface "LT IWC OB L";
    begin
        Initialize();

        X := Impl;
        Observer.Observe('x x', X.OBX());
        Observer.Observe('x fo', X.OBFO());
        Observer.Observe('x a', X.OBA());
        Observer.Observe('x l', X.OBL());
        FO := X;
        Observer.Observe('fo var fo', FO.OBFO());
        Observer.Observe('fo var a', FO.OBA());
        Observer.Observe('fo is x', Format(FO is "LT IWC OB X"));
        A := X;
        Observer.Observe('a var a', A.OBA());
        Observer.Observe('a is x', Format(A is "LT IWC OB X"));
        L := X;
        Observer.Observe('l var l', L.OBL());
        Observer.Observe('l is x', Format(L is "LT IWC OB X"));
        Observer.Expect('x x', 'local x');
        Observer.Expect('x fo', 'local fo');
        Observer.Expect('x a', 'local a');
        Observer.Expect('x l', 'local l');
        Observer.Expect('fo var fo', 'local fo');
        Observer.Expect('fo var a', 'local a');
        Observer.Expect('fo is x', 'Yes');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is x', 'Yes');
        Observer.Expect('l var l', 'local l');
        Observer.Expect('l is x', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a list of the other app over another list and a root of that app answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure ListOfOtherApp_OverItsOwnList()
    var
        Impl: Codeunit "LT IWC Impl NL";
        FM: Interface "LT IWF NL FM";
        FL: Interface "LT IWF NL FL";
        A: Interface "LT IWF NL A";
        B: Interface "LT IWF NL B";
        C: Interface "LT IWF NL C";
    begin
        Initialize();

        FM := Impl;
        Observer.Observe('fm fm', FM.NLFM());
        Observer.Observe('fm fl', FM.NLFL());
        Observer.Observe('fm a', FM.NLA());
        Observer.Observe('fm b', FM.NLB());
        Observer.Observe('fm c', FM.NLC());
        FL := FM;
        Observer.Observe('fl var fl', FL.NLFL());
        Observer.Observe('fl var a', FL.NLA());
        Observer.Observe('fl var b', FL.NLB());
        Observer.Observe('fl is fm', Format(FL is "LT IWF NL FM"));
        A := FM;
        Observer.Observe('a var a', A.NLA());
        Observer.Observe('a is fm', Format(A is "LT IWF NL FM"));
        B := FM;
        Observer.Observe('b var b', B.NLB());
        Observer.Observe('b is fm', Format(B is "LT IWF NL FM"));
        C := FM;
        Observer.Observe('c var c', C.NLC());
        Observer.Observe('c is fm', Format(C is "LT IWF NL FM"));
        Observer.Expect('fm fm', 'local fm');
        Observer.Expect('fm fl', 'local fl');
        Observer.Expect('fm a', 'local a');
        Observer.Expect('fm b', 'local b');
        Observer.Expect('fm c', 'local c');
        Observer.Expect('fl var fl', 'local fl');
        Observer.Expect('fl var a', 'local a');
        Observer.Expect('fl var b', 'local b');
        Observer.Expect('fl is fm', 'Yes');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is fm', 'Yes');
        Observer.Expect('b var b', 'local b');
        Observer.Expect('b is fm', 'Yes');
        Observer.Expect('c var c', 'local c');
        Observer.Expect('c is fm', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a list of the other app over a one-base interface and a root of that app answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure ListOfOtherApp_OverItsOneBaseInterface()
    var
        Impl: Codeunit "LT IWC Impl NO";
        FL: Interface "LT IWF NO FL";
        FO: Interface "LT IWF NO FO";
        A: Interface "LT IWF NO A";
        B: Interface "LT IWF NO B";
    begin
        Initialize();

        FL := Impl;
        Observer.Observe('fl fl', FL.NOFL());
        Observer.Observe('fl fo', FL.NOFO());
        Observer.Observe('fl a', FL.NOA());
        Observer.Observe('fl b', FL.NOB());
        FO := FL;
        Observer.Observe('fo var fo', FO.NOFO());
        Observer.Observe('fo var a', FO.NOA());
        Observer.Observe('fo is fl', Format(FO is "LT IWF NO FL"));
        A := FL;
        Observer.Observe('a var a', A.NOA());
        Observer.Observe('a is fl', Format(A is "LT IWF NO FL"));
        B := FL;
        Observer.Observe('b var b', B.NOB());
        Observer.Observe('b is fl', Format(B is "LT IWF NO FL"));
        Observer.Expect('fl fl', 'local fl');
        Observer.Expect('fl fo', 'local fo');
        Observer.Expect('fl a', 'local a');
        Observer.Expect('fl b', 'local b');
        Observer.Expect('fo var fo', 'local fo');
        Observer.Expect('fo var a', 'local a');
        Observer.Expect('fo is fl', 'Yes');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is fl', 'Yes');
        Observer.Expect('b var b', 'local b');
        Observer.Expect('b is fl', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a list of the other app over two one-base interfaces with the same root answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure ListOfOtherApp_OneRootTwice()
    var
        Impl: Codeunit "LT IWC Impl FD";
        FL: Interface "LT IWF FD FL";
        FO: Interface "LT IWF FD FO";
        A: Interface "LT IWF FD A";
        FP: Interface "LT IWF FD FP";
    begin
        Initialize();

        FL := Impl;
        Observer.Observe('fl fl', FL.FDFL());
        Observer.Observe('fl fo', FL.FDFO());
        Observer.Observe('fl a', FL.FDA());
        Observer.Observe('fl fp', FL.FDFP());
        FO := FL;
        Observer.Observe('fo var fo', FO.FDFO());
        Observer.Observe('fo var a', FO.FDA());
        Observer.Observe('fo is fl', Format(FO is "LT IWF FD FL"));
        A := FL;
        Observer.Observe('a var a', A.FDA());
        Observer.Observe('a is fl', Format(A is "LT IWF FD FL"));
        FP := FL;
        Observer.Observe('fp var fp', FP.FDFP());
        Observer.Observe('fp var a', FP.FDA());
        Observer.Observe('fp is fl', Format(FP is "LT IWF FD FL"));
        Observer.Expect('fl fl', 'local fl');
        Observer.Expect('fl fo', 'local fo');
        Observer.Expect('fl a', 'local a');
        Observer.Expect('fl fp', 'local fp');
        Observer.Expect('fo var fo', 'local fo');
        Observer.Expect('fo var a', 'local a');
        Observer.Expect('fo is fl', 'Yes');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is fl', 'Yes');
        Observer.Expect('fp var fp', 'local fp');
        Observer.Expect('fp var a', 'local a');
        Observer.Expect('fp is fl', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a local list of a local root and a local interface whose only base is a root of the other app answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure LocalInterfaceOverRootOfOtherApp_InLocalList()
    var
        Impl: Codeunit "LT IWC Impl LO";
        X: Interface "LT IWC LO X";
        Y: Interface "LT IWC LO Y";
        A: Interface "LT IWF LO A";
        L: Interface "LT IWC LO L";
    begin
        Initialize();

        X := Impl;
        Observer.Observe('x x', X.LOX());
        Observer.Observe('x y', X.LOY());
        Observer.Observe('x a', X.LOA());
        Observer.Observe('x l', X.LOL());
        Y := X;
        Observer.Observe('y var y', Y.LOY());
        Observer.Observe('y var a', Y.LOA());
        Observer.Observe('y is x', Format(Y is "LT IWC LO X"));
        A := X;
        Observer.Observe('a var a', A.LOA());
        Observer.Observe('a is x', Format(A is "LT IWC LO X"));
        L := X;
        Observer.Observe('l var l', L.LOL());
        Observer.Observe('l is x', Format(L is "LT IWC LO X"));
        Observer.Expect('x x', 'local x');
        Observer.Expect('x y', 'local y');
        Observer.Expect('x a', 'local a');
        Observer.Expect('x l', 'local l');
        Observer.Expect('y var y', 'local y');
        Observer.Expect('y var a', 'local a');
        Observer.Expect('y is x', 'Yes');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is x', 'Yes');
        Observer.Expect('l var l', 'local l');
        Observer.Expect('l is x', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a local list of two local one-base interfaces over the same root of the other app answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure RootOfOtherApp_UnderTwoLocalInterfaces()
    var
        Impl: Codeunit "LT IWC Impl LD";
        X: Interface "LT IWC LD X";
        Y: Interface "LT IWC LD Y";
        A: Interface "LT IWF LD A";
        Z: Interface "LT IWC LD Z";
    begin
        Initialize();

        X := Impl;
        Observer.Observe('x x', X.LDX());
        Observer.Observe('x y', X.LDY());
        Observer.Observe('x a', X.LDA());
        Observer.Observe('x z', X.LDZ());
        Y := X;
        Observer.Observe('y var y', Y.LDY());
        Observer.Observe('y var a', Y.LDA());
        Observer.Observe('y is x', Format(Y is "LT IWC LD X"));
        A := X;
        Observer.Observe('a var a', A.LDA());
        Observer.Observe('a is x', Format(A is "LT IWC LD X"));
        Z := X;
        Observer.Observe('z var z', Z.LDZ());
        Observer.Observe('z var a', Z.LDA());
        Observer.Observe('z is x', Format(Z is "LT IWC LD X"));
        Observer.Expect('x x', 'local x');
        Observer.Expect('x y', 'local y');
        Observer.Expect('x a', 'local a');
        Observer.Expect('x z', 'local z');
        Observer.Expect('y var y', 'local y');
        Observer.Expect('y var a', 'local a');
        Observer.Expect('y is x', 'Yes');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is x', 'Yes');
        Observer.Expect('z var z', 'local z');
        Observer.Expect('z var a', 'local a');
        Observer.Expect('z is x', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a local list of a root of the other app and a local interface over that root answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure RootOfOtherApp_DirectAndThroughLocalInterface()
    var
        Impl: Codeunit "LT IWC Impl DD";
        X: Interface "LT IWC DD X";
        Y: Interface "LT IWC DD Y";
        A: Interface "LT IWF DD A";
    begin
        Initialize();

        X := Impl;
        Observer.Observe('x x', X.DDX());
        Observer.Observe('x y', X.DDY());
        Observer.Observe('x a', X.DDA());
        Y := X;
        Observer.Observe('y var y', Y.DDY());
        Observer.Observe('y var a', Y.DDA());
        Observer.Observe('y is x', Format(Y is "LT IWC DD X"));
        A := X;
        Observer.Observe('a var a', A.DDA());
        Observer.Observe('a is x', Format(A is "LT IWC DD X"));
        Observer.Expect('x x', 'local x');
        Observer.Expect('x y', 'local y');
        Observer.Expect('x a', 'local a');
        Observer.Expect('y var y', 'local y');
        Observer.Expect('y var a', 'local a');
        Observer.Expect('y is x', 'Yes');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is x', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: the first of two lists of the other app that share a root, each with a local codeunit, answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure TwoListsOfOtherApp_NoLocalInterface_First()
    var
        Impl: Codeunit "LT IWC Impl S2";
        FL: Interface "LT IWF S2 FL";
        A: Interface "LT IWF S2 A";
        B: Interface "LT IWF S2 B";
    begin
        Initialize();

        FL := Impl;
        Observer.Observe('fl fl', FL.S2FL());
        Observer.Observe('fl a', FL.S2A());
        Observer.Observe('fl b', FL.S2B());
        A := FL;
        Observer.Observe('a var a', A.S2A());
        Observer.Observe('a is fl', Format(A is "LT IWF S2 FL"));
        B := FL;
        Observer.Observe('b var b', B.S2B());
        Observer.Observe('b is fl', Format(B is "LT IWF S2 FL"));
        Observer.Expect('fl fl', 'local fl');
        Observer.Expect('fl a', 'local a');
        Observer.Expect('fl b', 'local b');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is fl', 'Yes');
        Observer.Expect('b var b', 'local b');
        Observer.Expect('b is fl', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: the second of two lists of the other app that share a root, each with a local codeunit, answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure TwoListsOfOtherApp_NoLocalInterface_Second()
    var
        Impl: Codeunit "LT IWC Impl S22";
        FM: Interface "LT IWF S2 FM";
        A: Interface "LT IWF S2 A";
        C: Interface "LT IWF S2 C";
    begin
        Initialize();

        FM := Impl;
        Observer.Observe('fm fm', FM.S2FM());
        Observer.Observe('fm a', FM.S2A());
        Observer.Observe('fm c', FM.S2C());
        A := FM;
        Observer.Observe('a var a', A.S2A());
        Observer.Observe('a is fm', Format(A is "LT IWF S2 FM"));
        C := FM;
        Observer.Observe('c var c', C.S2C());
        Observer.Observe('c is fm', Format(C is "LT IWF S2 FM"));
        Observer.Expect('fm fm', 'local fm');
        Observer.Expect('fm a', 'local a');
        Observer.Expect('fm c', 'local c');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is fm', 'Yes');
        Observer.Expect('c var c', 'local c');
        Observer.Expect('c is fm', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a local list of two roots of the other app that a list of the other app extends too answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure LocalListBesideListOfOtherApp_Local()
    var
        Impl: Codeunit "LT IWC Impl SB";
        X: Interface "LT IWC SB X";
        A: Interface "LT IWF SB A";
        B: Interface "LT IWF SB B";
    begin
        Initialize();

        X := Impl;
        Observer.Observe('x x', X.SBX());
        Observer.Observe('x a', X.SBA());
        Observer.Observe('x b', X.SBB());
        A := X;
        Observer.Observe('a var a', A.SBA());
        Observer.Observe('a is x', Format(A is "LT IWC SB X"));
        B := X;
        Observer.Observe('b var b', B.SBB());
        Observer.Observe('b is x', Format(B is "LT IWC SB X"));
        Observer.Expect('x x', 'local x');
        Observer.Expect('x a', 'local a');
        Observer.Expect('x b', 'local b');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is x', 'Yes');
        Observer.Expect('b var b', 'local b');
        Observer.Expect('b is x', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a list of the other app over two roots that a local list extends too answers each member with the implementer's text, also through each base, and each base is that interface.
    [Test]
    procedure LocalListBesideListOfOtherApp_Other()
    var
        Impl: Codeunit "LT IWC Impl SB2";
        FL: Interface "LT IWF SB FL";
        A: Interface "LT IWF SB A";
        B: Interface "LT IWF SB B";
    begin
        Initialize();

        FL := Impl;
        Observer.Observe('fl fl', FL.SBFL());
        Observer.Observe('fl a', FL.SBA());
        Observer.Observe('fl b', FL.SBB());
        A := FL;
        Observer.Observe('a var a', A.SBA());
        Observer.Observe('a is fl', Format(A is "LT IWF SB FL"));
        B := FL;
        Observer.Observe('b var b', B.SBB());
        Observer.Observe('b is fl', Format(B is "LT IWF SB FL"));
        Observer.Expect('fl fl', 'local fl');
        Observer.Expect('fl a', 'local a');
        Observer.Expect('fl b', 'local b');
        Observer.Expect('a var a', 'local a');
        Observer.Expect('a is fl', 'Yes');
        Observer.Expect('b var b', 'local b');
        Observer.Expect('b is fl', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a member declared again with another parameter type or object is a second member: the argument picks one of the two through the list, and the base answers with its own.
    [Test]
    procedure RootOfOtherApp_MemberAgainWithOtherTypes()
    var
        LocalRow: Record "LT IWC TY Row";
        Row: Record "LT IWF Row";
        TempRow: Record "LT IWF Row" temporary;
        Impl: Codeunit "LT IWC Impl TY";
        RootImpl: Codeunit "LT IWC Impl T3";
        Tool: Codeunit "LT IWF Tool";
        Color: Enum "LT IWF Color";
        X: Interface "LT IWC TY X";
        T: Interface "LT IWF Types";
        Other: Interface "LT IWC TY Other";
        RootList: Interface "LT IWF T3 FL";
        Root: Interface "LT IWF T3 A";
        Roots: List of [Interface "LT IWF T3 A"];
        Texts: List of [Text];
        Integers: List of [Integer];
        Formula: DateFormula;
        Stream: InStream;
        Short: Text[10];
        Choice: Option First,Second;
        Number: Integer;
        Three: array[3] of Integer;
    begin
        Initialize();
        RootList := RootImpl;
        Root := RootList;

        X := Impl;
        Observer.Observe('list, option', X.WithOption(Choice));
        Observer.Observe('list, date formula', X.WithDateFormula(Formula));
        Observer.Observe('list, record id', X.WithRecordId(Row.RecordId()));
        Observer.Observe('list, instream', X.WithInStream(Stream));
        Observer.Observe('list, text list', X.WithTextList(Texts));
        Observer.Observe('list, array 3', X.WithArray(Three));
        Observer.Observe('list, length', X.WithLength(Short));
        Observer.Observe('list, row', X.WithRecord(Row));
        Observer.Observe('list, temporary', X.WithTemporary(TempRow));
        Observer.Observe('list, codeunit', X.WithCodeunit(Tool));
        Observer.Observe('list, enum', X.WithEnum(Color));
        Observer.Observe('list, interface', X.WithInterface(Root));
        Observer.Observe('list, interface list', X.WithInterfaceList(Roots));
        Observer.Observe('list, integer', X.WithOption(Number));
        Observer.Observe('list, integer list', X.WithTextList(Integers));
        Observer.Observe('list, other row', X.WithRecord(LocalRow));
        Observer.Observe('list, other codeunit', X.WithCodeunit(Observer));
        Observer.Observe('list, other', X.Other());
        T := X;
        Observer.Observe('base, option', T.WithOption(Choice));
        Observer.Observe('base, date formula', T.WithDateFormula(Formula));
        Observer.Observe('base, record id', T.WithRecordId(Row.RecordId()));
        Observer.Observe('base, instream', T.WithInStream(Stream));
        Observer.Observe('base, text list', T.WithTextList(Texts));
        Observer.Observe('base, array 3', T.WithArray(Three));
        Observer.Observe('base, length', T.WithLength(Short));
        Observer.Observe('base, row', T.WithRecord(Row));
        Observer.Observe('base, temporary', T.WithTemporary(TempRow));
        Observer.Observe('base, codeunit', T.WithCodeunit(Tool));
        Observer.Observe('base, enum', T.WithEnum(Color));
        Observer.Observe('base, interface', T.WithInterface(Root));
        Observer.Observe('base, interface list', T.WithInterfaceList(Roots));
        Observer.Observe('base is list', Format(T is "LT IWC TY X"));
        Other := X;
        Observer.Observe('other base, other', Other.Other());
        Observer.Observe('other base is list', Format(Other is "LT IWC TY X"));
        Observer.Expect('list, option', 'integer');
        Observer.Expect('list, date formula', 'dateformula');
        Observer.Expect('list, record id', 'recordid');
        Observer.Expect('list, instream', 'instream');
        Observer.Expect('list, text list', 'text list');
        Observer.Expect('list, array 3', 'array 3');
        Observer.Expect('list, length', 'length 10');
        Observer.Expect('list, row', 'fixture row');
        Observer.Expect('list, temporary', 'temporary');
        Observer.Expect('list, codeunit', 'fixture tool');
        Observer.Expect('list, enum', 'enum');
        Observer.Expect('list, interface', 'interface');
        Observer.Expect('list, interface list', 'interface list');
        Observer.Expect('list, integer', 'integer');
        Observer.Expect('list, integer list', 'integer list');
        Observer.Expect('list, other row', 'local row');
        Observer.Expect('list, other codeunit', 'observer');
        Observer.Expect('list, other', 'other');
        Observer.Expect('base, option', 'option');
        Observer.Expect('base, date formula', 'dateformula');
        Observer.Expect('base, record id', 'recordid');
        Observer.Expect('base, instream', 'instream');
        Observer.Expect('base, text list', 'text list');
        Observer.Expect('base, array 3', 'array 3');
        Observer.Expect('base, length', 'length 10');
        Observer.Expect('base, row', 'fixture row');
        Observer.Expect('base, temporary', 'temporary');
        Observer.Expect('base, codeunit', 'fixture tool');
        Observer.Expect('base, enum', 'enum');
        Observer.Expect('base, interface', 'interface');
        Observer.Expect('base, interface list', 'interface list');
        Observer.Expect('base is list', 'Yes');
        Observer.Expect('other base, other', 'other');
        Observer.Expect('other base is list', 'Yes');
        Observer.Verify();
    end;

    local procedure Initialize()
    begin
        Clear(Observer);
    end;
}
