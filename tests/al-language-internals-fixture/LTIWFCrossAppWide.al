// Interfaces for the second set of cross-app cells of interfaces that extend a list (al-runner issue 10632): lists of this app over
// three and over twelve roots, over another list and over a one-base interface of this app, and lists and roots that the test
// app (language/interfaces/general/LTIWCrossAppWide.Codeunit.al) puts beside other bases. Each cell has interfaces of its own (the
// two letters or letter and number in the name), so no cell shares a family with another. LTIXFCrossAppList.al has the first set.
interface "LT IWF T3 A"
{
    procedure T3A(): Text;
}

interface "LT IWF T3 B"
{
    procedure T3B(): Text;
}

interface "LT IWF T3 C"
{
    procedure T3C(): Text;
}

interface "LT IWF T3 FL" extends "LT IWF T3 A", "LT IWF T3 B", "LT IWF T3 C"
{
    procedure T3FL(): Text;
}

codeunit 61062 "LT IWF Impl T3" implements "LT IWF T3 FL"
{
    procedure T3FL(): Text
    begin
        exit('fixture fl');
    end;

    procedure T3A(): Text
    begin
        exit('fixture a');
    end;

    procedure T3B(): Text
    begin
        exit('fixture b');
    end;

    procedure T3C(): Text
    begin
        exit('fixture c');
    end;
}

enum 61063 "LT IWF Kind T3" implements "LT IWF T3 FL"
{
    Extensible = false;

    value(0; Plain)
    {
        Implementation = "LT IWF T3 FL" = "LT IWF Impl T3";
    }
}

interface "LT IWF T12 R1"
{
    procedure T12R1(): Text;
}

interface "LT IWF T12 R2"
{
    procedure T12R2(): Text;
}

interface "LT IWF T12 R3"
{
    procedure T12R3(): Text;
}

interface "LT IWF T12 R4"
{
    procedure T12R4(): Text;
}

interface "LT IWF T12 R5"
{
    procedure T12R5(): Text;
}

interface "LT IWF T12 R6"
{
    procedure T12R6(): Text;
}

interface "LT IWF T12 R7"
{
    procedure T12R7(): Text;
}

interface "LT IWF T12 R8"
{
    procedure T12R8(): Text;
}

interface "LT IWF T12 R9"
{
    procedure T12R9(): Text;
}

interface "LT IWF T12 R10"
{
    procedure T12R10(): Text;
}

interface "LT IWF T12 R11"
{
    procedure T12R11(): Text;
}

interface "LT IWF T12 R12"
{
    procedure T12R12(): Text;
}

interface "LT IWF T12 FL" extends "LT IWF T12 R1", "LT IWF T12 R2", "LT IWF T12 R3", "LT IWF T12 R4", "LT IWF T12 R5", "LT IWF T12 R6", "LT IWF T12 R7", "LT IWF T12 R8", "LT IWF T12 R9", "LT IWF T12 R10", "LT IWF T12 R11", "LT IWF T12 R12"
{
    procedure T12FL(): Text;
}

codeunit 61064 "LT IWF Impl T12" implements "LT IWF T12 FL"
{
    procedure T12FL(): Text
    begin
        exit('fixture fl');
    end;

    procedure T12R1(): Text
    begin
        exit('fixture r1');
    end;

    procedure T12R2(): Text
    begin
        exit('fixture r2');
    end;

    procedure T12R3(): Text
    begin
        exit('fixture r3');
    end;

    procedure T12R4(): Text
    begin
        exit('fixture r4');
    end;

    procedure T12R5(): Text
    begin
        exit('fixture r5');
    end;

    procedure T12R6(): Text
    begin
        exit('fixture r6');
    end;

    procedure T12R7(): Text
    begin
        exit('fixture r7');
    end;

    procedure T12R8(): Text
    begin
        exit('fixture r8');
    end;

    procedure T12R9(): Text
    begin
        exit('fixture r9');
    end;

    procedure T12R10(): Text
    begin
        exit('fixture r10');
    end;

    procedure T12R11(): Text
    begin
        exit('fixture r11');
    end;

    procedure T12R12(): Text
    begin
        exit('fixture r12');
    end;
}

interface "LT IWF E3 A"
{
    procedure E3A(): Text;
}

interface "LT IWF E3 B"
{
    procedure E3B(): Text;
}

interface "LT IWF E3 C"
{
    procedure E3C(): Text;
}

interface "LT IWF E3 FL" extends "LT IWF E3 A", "LT IWF E3 B", "LT IWF E3 C"
{
    procedure E3FL(): Text;
}

interface "LT IWF BL A"
{
    procedure BLA(): Text;
}

interface "LT IWF BL B"
{
    procedure BLB(): Text;
}

interface "LT IWF BL FL" extends "LT IWF BL A", "LT IWF BL B"
{
    procedure BLFL(): Text;
}

interface "LT IWF LB A"
{
    procedure LBA(): Text;
}

interface "LT IWF LB B"
{
    procedure LBB(): Text;
}

interface "LT IWF LB FL" extends "LT IWF LB A", "LT IWF LB B"
{
    procedure LBFL(): Text;
}

interface "LT IWF WR A"
{
    procedure WRA(): Text;
}

interface "LT IWF WR B"
{
    procedure WRB(): Text;
}

interface "LT IWF WR FL" extends "LT IWF WR A", "LT IWF WR B"
{
    procedure WRFL(): Text;
}

interface "LT IWF BR A"
{
    procedure BRA(): Text;
}

interface "LT IWF BR B"
{
    procedure BRB(): Text;
}

interface "LT IWF BR FL" extends "LT IWF BR A", "LT IWF BR B"
{
    procedure BRFL(): Text;
}

interface "LT IWF BR C"
{
    procedure BRC(): Text;
}

interface "LT IWF OR A"
{
    procedure ORA(): Text;
}

interface "LT IWF OR B"
{
    procedure ORB(): Text;
}

interface "LT IWF OR FL" extends "LT IWF OR A", "LT IWF OR B"
{
    procedure ORFL(): Text;
}

interface "LT IWF LL A"
{
    procedure LLA(): Text;
}

interface "LT IWF LL B"
{
    procedure LLB(): Text;
}

interface "LT IWF LL FL" extends "LT IWF LL A", "LT IWF LL B"
{
    procedure LLFL(): Text;
}

interface "LT IWF TL A"
{
    procedure TLA(): Text;
}

interface "LT IWF TL B"
{
    procedure TLB(): Text;
}

interface "LT IWF TL FL" extends "LT IWF TL A", "LT IWF TL B"
{
    procedure TLFL(): Text;
}

interface "LT IWF TL C"
{
    procedure TLC(): Text;
}

interface "LT IWF TL D"
{
    procedure TLD(): Text;
}

interface "LT IWF TL FM" extends "LT IWF TL C", "LT IWF TL D"
{
    procedure TLFM(): Text;
}

interface "LT IWF SR A"
{
    procedure SRA(): Text;
}

interface "LT IWF SR B"
{
    procedure SRB(): Text;
}

interface "LT IWF SR FL" extends "LT IWF SR A", "LT IWF SR B"
{
    procedure SRFL(): Text;
}

interface "LT IWF SR C"
{
    procedure SRC(): Text;
}

interface "LT IWF SR FM" extends "LT IWF SR A", "LT IWF SR C"
{
    procedure SRFM(): Text;
}

interface "LT IWF TB A"
{
    procedure TBA(): Text;
}

interface "LT IWF TB B"
{
    procedure TBB(): Text;
}

interface "LT IWF TB FL" extends "LT IWF TB A", "LT IWF TB B"
{
    procedure TBFL(): Text;
}

interface "LT IWF TB C"
{
    procedure TBC(): Text;
}

interface "LT IWF CB A"
{
    procedure CBA(): Text;
}

interface "LT IWF CB B"
{
    procedure CBB(): Text;
}

interface "LT IWF CB FL" extends "LT IWF CB A", "LT IWF CB B"
{
    procedure CBFL(): Text;
}

interface "LT IWF CB FC" extends "LT IWF CB FL"
{
    procedure CBFC(): Text;
}

interface "LT IWF OB A"
{
    procedure OBA(): Text;
}

interface "LT IWF OB FO" extends "LT IWF OB A"
{
    procedure OBFO(): Text;
}

interface "LT IWF NL A"
{
    procedure NLA(): Text;
}

interface "LT IWF NL B"
{
    procedure NLB(): Text;
}

interface "LT IWF NL FL" extends "LT IWF NL A", "LT IWF NL B"
{
    procedure NLFL(): Text;
}

interface "LT IWF NL C"
{
    procedure NLC(): Text;
}

interface "LT IWF NL FM" extends "LT IWF NL FL", "LT IWF NL C"
{
    procedure NLFM(): Text;
}

interface "LT IWF NO A"
{
    procedure NOA(): Text;
}

interface "LT IWF NO B"
{
    procedure NOB(): Text;
}

interface "LT IWF NO FO" extends "LT IWF NO A"
{
    procedure NOFO(): Text;
}

interface "LT IWF NO FL" extends "LT IWF NO FO", "LT IWF NO B"
{
    procedure NOFL(): Text;
}

interface "LT IWF FD A"
{
    procedure FDA(): Text;
}

interface "LT IWF FD FO" extends "LT IWF FD A"
{
    procedure FDFO(): Text;
}

interface "LT IWF FD FP" extends "LT IWF FD A"
{
    procedure FDFP(): Text;
}

interface "LT IWF FD FL" extends "LT IWF FD FO", "LT IWF FD FP"
{
    procedure FDFL(): Text;
}

interface "LT IWF LO A"
{
    procedure LOA(): Text;
}

interface "LT IWF LD A"
{
    procedure LDA(): Text;
}

interface "LT IWF DD A"
{
    procedure DDA(): Text;
}

interface "LT IWF S2 A"
{
    procedure S2A(): Text;
}

interface "LT IWF S2 B"
{
    procedure S2B(): Text;
}

interface "LT IWF S2 FL" extends "LT IWF S2 A", "LT IWF S2 B"
{
    procedure S2FL(): Text;
}

interface "LT IWF S2 C"
{
    procedure S2C(): Text;
}

interface "LT IWF S2 FM" extends "LT IWF S2 A", "LT IWF S2 C"
{
    procedure S2FM(): Text;
}

interface "LT IWF SB A"
{
    procedure SBA(): Text;
}

interface "LT IWF SB B"
{
    procedure SBB(): Text;
}

interface "LT IWF SB FL" extends "LT IWF SB A", "LT IWF SB B"
{
    procedure SBFL(): Text;
}

table 61065 "LT IWF Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }
}

codeunit 61065 "LT IWF Tool"
{
}

enum 61065 "LT IWF Color"
{
    value(0; Red) { }
}

page 61065 "LT IWF Card"
{
    ApplicationArea = All;
}

// One member per kind of parameter type. The test app and must-not-compile cases 3930 to 3933 declare the members again.
interface "LT IWF Types"
{
    procedure WithOption(P: Option): Text;
    procedure WithDateFormula(P: DateFormula): Text;
    procedure WithRecordId(P: RecordId): Text;
    procedure WithInStream(P: InStream): Text;
    procedure WithTextList(P: List of [Text]): Text;
    procedure WithArray(P: array[3] of Integer): Text;
    procedure WithLength(P: Text[10]): Text;
    procedure WithRecord(P: Record "LT IWF Row"): Text;
    procedure WithTemporary(P: Record "LT IWF Row" temporary): Text;
    procedure WithCodeunit(P: Codeunit "LT IWF Tool"): Text;
    procedure WithEnum(P: Enum "LT IWF Color"): Text;
    procedure WithInterface(P: Interface "LT IWF T3 A"): Text;
    procedure WithInterfaceList(P: List of [Interface "LT IWF T3 A"]): Text;
}

interface "LT IWF Paged"
{
    procedure WithPage(P: Page "LT IWF Card"): Text;
    procedure WithPages(P: array[2] of Page "LT IWF Card"; Number: Integer): Text;
}

// A list of this app whose first root has the members of "LT IWF Types".
interface "LT IWF Side"
{
    procedure Side(): Text;
}

interface "LT IWF TypeList" extends "LT IWF Types", "LT IWF Side"
{
}
