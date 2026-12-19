// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 96606..96615
// local object: a table procedure that assigns to xRec while a Validate runs (xRec blank or not), and who reads xRec afterwards
// Probe (al-runner issue 6924, runner PR 10963): the table procedures AssignX style assign xRec.Name, xRec.Code, xRec := Rec or xRec.Init(). The call sits in the OnBeforeValidate subscriber (Bs), the
//  OnAfterValidate subscriber (As), the OnValidate trigger of the table (Tr) or an extension OnBeforeValidate trigger (Eb). xRec blank (Init, Code set, Validate) or filled (stored row). Stored and temporary.
//  Every later reader (subscribers, trigger, extension trigger, the caller after Validate) logs xRec and Rec.
// Result (measured, identical on 27.5, 28.5 and 29.0): see the Expect lines.
// Not measured: a procedure that assigns xRec of a record other than the one validated, Insert/Modify/Delete as the caller, a table with TableType Temporary and a start view (see XRecAssignRecView.al). The AsgRc cells do not show whether xRec := Rec ran (the shown fields are equal in xRec and Rec); XRecAssignRecView.al shows it.
// BC versions: 27, 28, 29

codeunit 96606 "XB Log"
{
    SingleInstance = true;

    var
        Lines: Text;

    procedure Put(Line: Text)
    begin
        if Lines <> '' then
            Lines += ' ## ';
        Lines += Line;
    end;

    procedure Take() Result: Text
    begin
        Result := Lines;
        Lines := '';
    end;
}

table 96607 "XB Row"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Val; Code[20]) { }
        field(3; Name; Text[30]) { }
        field(10; FNmBs; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T FNmBs ' + xRec.Snap() + ' | ' + Snap());
                L.Put('T out ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        field(11; FNmAs; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T FNmAs ' + xRec.Snap() + ' | ' + Snap());
                L.Put('T out ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        field(12; FNmTr; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T FNmTr ' + xRec.Snap() + ' | ' + Snap());
                AssignNm();
                L.Put('T out ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        field(13; FNmEb; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T FNmEb ' + xRec.Snap() + ' | ' + Snap());
                L.Put('T out ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        field(14; FCdBs; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T FCdBs ' + xRec.Snap() + ' | ' + Snap());
                L.Put('T out ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        field(15; FCdAs; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T FCdAs ' + xRec.Snap() + ' | ' + Snap());
                L.Put('T out ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        field(16; FCdTr; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T FCdTr ' + xRec.Snap() + ' | ' + Snap());
                AssignCd();
                L.Put('T out ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        field(17; FCdEb; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T FCdEb ' + xRec.Snap() + ' | ' + Snap());
                L.Put('T out ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        field(18; FRcBs; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T FRcBs ' + xRec.Snap() + ' | ' + Snap());
                L.Put('T out ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        field(19; FRcAs; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T FRcAs ' + xRec.Snap() + ' | ' + Snap());
                L.Put('T out ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        field(20; FRcTr; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T FRcTr ' + xRec.Snap() + ' | ' + Snap());
                AssignRc();
                L.Put('T out ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        field(21; FRcEb; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T FRcEb ' + xRec.Snap() + ' | ' + Snap());
                L.Put('T out ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        field(22; FInBs; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T FInBs ' + xRec.Snap() + ' | ' + Snap());
                L.Put('T out ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        field(23; FInAs; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T FInAs ' + xRec.Snap() + ' | ' + Snap());
                L.Put('T out ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        field(24; FInTr; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T FInTr ' + xRec.Snap() + ' | ' + Snap());
                AssignIn();
                L.Put('T out ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        field(25; FInEb; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T FInEb ' + xRec.Snap() + ' | ' + Snap());
                L.Put('T out ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    var
        L: Codeunit "XB Log";

    procedure Snap(): Text
    begin
        exit(Format("Code") + '/' + Val + '/' + Name);
    end;

    procedure AssignNm()
    begin
        xRec.Name := 'ASSIGNED';
    end;

    procedure AssignCd()
    begin
        xRec.Code := 'XK';
    end;

    procedure AssignRc()
    begin
        xRec := Rec;
    end;

    procedure AssignIn()
    begin
        xRec.Init();
    end;
}

tableextension 96608 "XB Row Ext" extends "XB Row"
{
    fields
    {
        modify(FNmBs)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('EB ' + xRec.Snap() + ' | ' + Snap());
            end;

            trigger OnAfterValidate()
            begin
                L.Put('EA ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        modify(FNmAs)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('EB ' + xRec.Snap() + ' | ' + Snap());
            end;

            trigger OnAfterValidate()
            begin
                L.Put('EA ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        modify(FNmTr)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('EB ' + xRec.Snap() + ' | ' + Snap());
            end;

            trigger OnAfterValidate()
            begin
                L.Put('EA ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        modify(FNmEb)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('EB ' + xRec.Snap() + ' | ' + Snap());
                AssignNm();
                L.Put('EB out ' + xRec.Snap() + ' | ' + Snap());
            end;

            trigger OnAfterValidate()
            begin
                L.Put('EA ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        modify(FCdBs)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('EB ' + xRec.Snap() + ' | ' + Snap());
            end;

            trigger OnAfterValidate()
            begin
                L.Put('EA ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        modify(FCdAs)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('EB ' + xRec.Snap() + ' | ' + Snap());
            end;

            trigger OnAfterValidate()
            begin
                L.Put('EA ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        modify(FCdTr)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('EB ' + xRec.Snap() + ' | ' + Snap());
            end;

            trigger OnAfterValidate()
            begin
                L.Put('EA ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        modify(FCdEb)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('EB ' + xRec.Snap() + ' | ' + Snap());
                AssignCd();
                L.Put('EB out ' + xRec.Snap() + ' | ' + Snap());
            end;

            trigger OnAfterValidate()
            begin
                L.Put('EA ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        modify(FRcBs)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('EB ' + xRec.Snap() + ' | ' + Snap());
            end;

            trigger OnAfterValidate()
            begin
                L.Put('EA ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        modify(FRcAs)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('EB ' + xRec.Snap() + ' | ' + Snap());
            end;

            trigger OnAfterValidate()
            begin
                L.Put('EA ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        modify(FRcTr)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('EB ' + xRec.Snap() + ' | ' + Snap());
            end;

            trigger OnAfterValidate()
            begin
                L.Put('EA ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        modify(FRcEb)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('EB ' + xRec.Snap() + ' | ' + Snap());
                AssignRc();
                L.Put('EB out ' + xRec.Snap() + ' | ' + Snap());
            end;

            trigger OnAfterValidate()
            begin
                L.Put('EA ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        modify(FInBs)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('EB ' + xRec.Snap() + ' | ' + Snap());
            end;

            trigger OnAfterValidate()
            begin
                L.Put('EA ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        modify(FInAs)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('EB ' + xRec.Snap() + ' | ' + Snap());
            end;

            trigger OnAfterValidate()
            begin
                L.Put('EA ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        modify(FInTr)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('EB ' + xRec.Snap() + ' | ' + Snap());
            end;

            trigger OnAfterValidate()
            begin
                L.Put('EA ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
        modify(FInEb)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('EB ' + xRec.Snap() + ' | ' + Snap());
                AssignIn();
                L.Put('EB out ' + xRec.Snap() + ' | ' + Snap());
            end;

            trigger OnAfterValidate()
            begin
                L.Put('EA ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
    }

    var
        L: Codeunit "XB Log";
}

codeunit 96609 "XB Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnBeforeValidateEvent', 'FNmBs', false, false)]
    local procedure BFNmBs(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.AssignNm();
        L.Put('B out ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnAfterValidateEvent', 'FNmBs', false, false)]
    local procedure AFNmBs(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnBeforeValidateEvent', 'FNmAs', false, false)]
    local procedure BFNmAs(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnAfterValidateEvent', 'FNmAs', false, false)]
    local procedure AFNmAs(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.AssignNm();
        L.Put('A out ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnBeforeValidateEvent', 'FNmTr', false, false)]
    local procedure BFNmTr(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnAfterValidateEvent', 'FNmTr', false, false)]
    local procedure AFNmTr(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnBeforeValidateEvent', 'FNmEb', false, false)]
    local procedure BFNmEb(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnAfterValidateEvent', 'FNmEb', false, false)]
    local procedure AFNmEb(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnBeforeValidateEvent', 'FCdBs', false, false)]
    local procedure BFCdBs(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.AssignCd();
        L.Put('B out ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnAfterValidateEvent', 'FCdBs', false, false)]
    local procedure AFCdBs(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnBeforeValidateEvent', 'FCdAs', false, false)]
    local procedure BFCdAs(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnAfterValidateEvent', 'FCdAs', false, false)]
    local procedure AFCdAs(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.AssignCd();
        L.Put('A out ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnBeforeValidateEvent', 'FCdTr', false, false)]
    local procedure BFCdTr(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnAfterValidateEvent', 'FCdTr', false, false)]
    local procedure AFCdTr(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnBeforeValidateEvent', 'FCdEb', false, false)]
    local procedure BFCdEb(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnAfterValidateEvent', 'FCdEb', false, false)]
    local procedure AFCdEb(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnBeforeValidateEvent', 'FRcBs', false, false)]
    local procedure BFRcBs(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.AssignRc();
        L.Put('B out ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnAfterValidateEvent', 'FRcBs', false, false)]
    local procedure AFRcBs(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnBeforeValidateEvent', 'FRcAs', false, false)]
    local procedure BFRcAs(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnAfterValidateEvent', 'FRcAs', false, false)]
    local procedure AFRcAs(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.AssignRc();
        L.Put('A out ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnBeforeValidateEvent', 'FRcTr', false, false)]
    local procedure BFRcTr(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnAfterValidateEvent', 'FRcTr', false, false)]
    local procedure AFRcTr(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnBeforeValidateEvent', 'FRcEb', false, false)]
    local procedure BFRcEb(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnAfterValidateEvent', 'FRcEb', false, false)]
    local procedure AFRcEb(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnBeforeValidateEvent', 'FInBs', false, false)]
    local procedure BFInBs(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.AssignIn();
        L.Put('B out ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnAfterValidateEvent', 'FInBs', false, false)]
    local procedure AFInBs(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnBeforeValidateEvent', 'FInAs', false, false)]
    local procedure BFInAs(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnAfterValidateEvent', 'FInAs', false, false)]
    local procedure AFInAs(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.AssignIn();
        L.Put('A out ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnBeforeValidateEvent', 'FInTr', false, false)]
    local procedure BFInTr(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnAfterValidateEvent', 'FInTr', false, false)]
    local procedure AFInTr(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnBeforeValidateEvent', 'FInEb', false, false)]
    local procedure BFInEb(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB Row", 'OnAfterValidateEvent', 'FInEb', false, false)]
    local procedure AFInEb(var Rec: Record "XB Row"; var xRec: Record "XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XB Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;
}

codeunit 96615 "XB Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "XB Log";

    local procedure ObserveLog(Text: Text)
    var
        Piece: Text;
        Line: Text;
        Part: Integer;
        Pos: Integer;
    begin
        // pieces of at most about 1000 characters, cut between log lines, so that every piece is asserted
        while Text <> '' do begin
            Pos := StrPos(Text, ' ## ');
            if Pos = 0 then begin
                Line := Text;
                Text := '';
            end else begin
                Line := CopyStr(Text, 1, Pos - 1);
                Text := CopyStr(Text, Pos + 4);
            end;
            if (Piece <> '') and (StrLen(Piece) + StrLen(Line) > 1000) then begin
                Part += 1;
                Observer.Observe('log' + Format(Part), Piece);
                Piece := '';
            end;
            if Piece <> '' then
                Piece += ' ## ';
            Piece += Line;
        end;
        Part += 1;
        Observer.Observe('log' + Format(Part), Piece);
    end;

    local procedure Seed(var R: Record "XB Row")
    begin
        R.Reset();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'a';
        R.Name := 'orig';
        R.Insert();
        Log.Take();
    end;

    [Test]
    procedure AsgNm_Bs_Stored_Blank()
    // CLAIM: a table procedure that sets xRec.Name is called in the OnBefore subscriber; stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FNmBs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## B out A//ASSIGNED | A// ## EB A//ASSIGNED | A// ## T FNmBs A//ASSIGNED | A// ## T out A//ASSIGNED | A// ## EA A//ASSIGNED | A// ## A A//ASSIGNED | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgNm_Bs_Stored_Full()
    // CLAIM: a table procedure that sets xRec.Name is called in the OnBefore subscriber; stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FNmBs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## B out A/A/ASSIGNED | A/A/orig ## EB A/A/ASSIGNED | A/A/orig ## T FNmBs A/A/ASSIGNED | A/A/orig ## T out A/A/ASSIGNED | A/A/orig ## EA A/A/ASSIGNED | A/A/orig ## A A/A/ASSIGNED | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgNm_Bs_Temp_Blank()
    // CLAIM: a table procedure that sets xRec.Name is called in the OnBefore subscriber; temporary variable of the stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FNmBs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## B out A//ASSIGNED | A// ## EB A//ASSIGNED | A// ## T FNmBs A//ASSIGNED | A// ## T out A//ASSIGNED | A// ## EA A//ASSIGNED | A// ## A A//ASSIGNED | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgNm_Bs_Temp_Full()
    // CLAIM: a table procedure that sets xRec.Name is called in the OnBefore subscriber; temporary variable of the stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FNmBs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## B out A/A/ASSIGNED | A/A/orig ## EB A/A/ASSIGNED | A/A/orig ## T FNmBs A/A/ASSIGNED | A/A/orig ## T out A/A/ASSIGNED | A/A/orig ## EA A/A/ASSIGNED | A/A/orig ## A A/A/ASSIGNED | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgNm_As_Stored_Blank()
    // CLAIM: a table procedure that sets xRec.Name is called in the OnAfter subscriber; stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FNmAs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## T FNmAs A// | A// ## T out A// | A// ## EA A// | A// ## A A// | A// ## A out A//ASSIGNED | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgNm_As_Stored_Full()
    // CLAIM: a table procedure that sets xRec.Name is called in the OnAfter subscriber; stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FNmAs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## T FNmAs A/A/orig | A/A/orig ## T out A/A/orig | A/A/orig ## EA A/A/orig | A/A/orig ## A A/A/orig | A/A/orig ## A out A/A/ASSIGNED | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgNm_As_Temp_Blank()
    // CLAIM: a table procedure that sets xRec.Name is called in the OnAfter subscriber; temporary variable of the stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FNmAs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## T FNmAs A// | A// ## T out A// | A// ## EA A// | A// ## A A// | A// ## A out A//ASSIGNED | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgNm_As_Temp_Full()
    // CLAIM: a table procedure that sets xRec.Name is called in the OnAfter subscriber; temporary variable of the stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FNmAs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## T FNmAs A/A/orig | A/A/orig ## T out A/A/orig | A/A/orig ## EA A/A/orig | A/A/orig ## A A/A/orig | A/A/orig ## A out A/A/ASSIGNED | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgNm_Tr_Stored_Blank()
    // CLAIM: a table procedure that sets xRec.Name is called in the table OnValidate trigger; stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FNmTr, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## T FNmTr A// | A// ## T out A//ASSIGNED | A// ## EA A//ASSIGNED | A// ## A A//ASSIGNED | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgNm_Tr_Stored_Full()
    // CLAIM: a table procedure that sets xRec.Name is called in the table OnValidate trigger; stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FNmTr, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## T FNmTr A/A/orig | A/A/orig ## T out A/A/ASSIGNED | A/A/orig ## EA A/A/ASSIGNED | A/A/orig ## A A/A/ASSIGNED | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgNm_Tr_Temp_Blank()
    // CLAIM: a table procedure that sets xRec.Name is called in the table OnValidate trigger; temporary variable of the stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FNmTr, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## T FNmTr A// | A// ## T out A//ASSIGNED | A// ## EA A//ASSIGNED | A// ## A A//ASSIGNED | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgNm_Tr_Temp_Full()
    // CLAIM: a table procedure that sets xRec.Name is called in the table OnValidate trigger; temporary variable of the stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FNmTr, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## T FNmTr A/A/orig | A/A/orig ## T out A/A/ASSIGNED | A/A/orig ## EA A/A/ASSIGNED | A/A/orig ## A A/A/ASSIGNED | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgNm_Eb_Stored_Blank()
    // CLAIM: a table procedure that sets xRec.Name is called in the extension OnBeforeValidate trigger; stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FNmEb, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## EB out A//ASSIGNED | A// ## T FNmEb A//ASSIGNED | A// ## T out A//ASSIGNED | A// ## EA A//ASSIGNED | A// ## A A//ASSIGNED | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgNm_Eb_Stored_Full()
    // CLAIM: a table procedure that sets xRec.Name is called in the extension OnBeforeValidate trigger; stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FNmEb, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## EB out A/A/ASSIGNED | A/A/orig ## T FNmEb A/A/ASSIGNED | A/A/orig ## T out A/A/ASSIGNED | A/A/orig ## EA A/A/ASSIGNED | A/A/orig ## A A/A/ASSIGNED | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgNm_Eb_Temp_Blank()
    // CLAIM: a table procedure that sets xRec.Name is called in the extension OnBeforeValidate trigger; temporary variable of the stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FNmEb, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## EB out A//ASSIGNED | A// ## T FNmEb A//ASSIGNED | A// ## T out A//ASSIGNED | A// ## EA A//ASSIGNED | A// ## A A//ASSIGNED | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgNm_Eb_Temp_Full()
    // CLAIM: a table procedure that sets xRec.Name is called in the extension OnBeforeValidate trigger; temporary variable of the stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FNmEb, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## EB out A/A/ASSIGNED | A/A/orig ## T FNmEb A/A/ASSIGNED | A/A/orig ## T out A/A/ASSIGNED | A/A/orig ## EA A/A/ASSIGNED | A/A/orig ## A A/A/ASSIGNED | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgCd_Bs_Stored_Blank()
    // CLAIM: a table procedure that sets xRec.Code is called in the OnBefore subscriber; stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FCdBs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## B out XK// | A// ## EB XK// | A// ## T FCdBs XK// | A// ## T out XK// | A// ## EA XK// | A// ## A XK// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgCd_Bs_Stored_Full()
    // CLAIM: a table procedure that sets xRec.Code is called in the OnBefore subscriber; stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FCdBs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## B out XK/A/orig | A/A/orig ## EB XK/A/orig | A/A/orig ## T FCdBs XK/A/orig | A/A/orig ## T out XK/A/orig | A/A/orig ## EA XK/A/orig | A/A/orig ## A XK/A/orig | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgCd_Bs_Temp_Blank()
    // CLAIM: a table procedure that sets xRec.Code is called in the OnBefore subscriber; temporary variable of the stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FCdBs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## B out XK// | A// ## EB XK// | A// ## T FCdBs XK// | A// ## T out XK// | A// ## EA XK// | A// ## A XK// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgCd_Bs_Temp_Full()
    // CLAIM: a table procedure that sets xRec.Code is called in the OnBefore subscriber; temporary variable of the stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FCdBs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## B out XK/A/orig | A/A/orig ## EB XK/A/orig | A/A/orig ## T FCdBs XK/A/orig | A/A/orig ## T out XK/A/orig | A/A/orig ## EA XK/A/orig | A/A/orig ## A XK/A/orig | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgCd_As_Stored_Blank()
    // CLAIM: a table procedure that sets xRec.Code is called in the OnAfter subscriber; stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FCdAs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## T FCdAs A// | A// ## T out A// | A// ## EA A// | A// ## A A// | A// ## A out XK// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgCd_As_Stored_Full()
    // CLAIM: a table procedure that sets xRec.Code is called in the OnAfter subscriber; stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FCdAs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## T FCdAs A/A/orig | A/A/orig ## T out A/A/orig | A/A/orig ## EA A/A/orig | A/A/orig ## A A/A/orig | A/A/orig ## A out XK/A/orig | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgCd_As_Temp_Blank()
    // CLAIM: a table procedure that sets xRec.Code is called in the OnAfter subscriber; temporary variable of the stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FCdAs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## T FCdAs A// | A// ## T out A// | A// ## EA A// | A// ## A A// | A// ## A out XK// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgCd_As_Temp_Full()
    // CLAIM: a table procedure that sets xRec.Code is called in the OnAfter subscriber; temporary variable of the stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FCdAs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## T FCdAs A/A/orig | A/A/orig ## T out A/A/orig | A/A/orig ## EA A/A/orig | A/A/orig ## A A/A/orig | A/A/orig ## A out XK/A/orig | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgCd_Tr_Stored_Blank()
    // CLAIM: a table procedure that sets xRec.Code is called in the table OnValidate trigger; stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FCdTr, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## T FCdTr A// | A// ## T out XK// | A// ## EA XK// | A// ## A XK// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgCd_Tr_Stored_Full()
    // CLAIM: a table procedure that sets xRec.Code is called in the table OnValidate trigger; stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FCdTr, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## T FCdTr A/A/orig | A/A/orig ## T out XK/A/orig | A/A/orig ## EA XK/A/orig | A/A/orig ## A XK/A/orig | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgCd_Tr_Temp_Blank()
    // CLAIM: a table procedure that sets xRec.Code is called in the table OnValidate trigger; temporary variable of the stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FCdTr, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## T FCdTr A// | A// ## T out XK// | A// ## EA XK// | A// ## A XK// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgCd_Tr_Temp_Full()
    // CLAIM: a table procedure that sets xRec.Code is called in the table OnValidate trigger; temporary variable of the stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FCdTr, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## T FCdTr A/A/orig | A/A/orig ## T out XK/A/orig | A/A/orig ## EA XK/A/orig | A/A/orig ## A XK/A/orig | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgCd_Eb_Stored_Blank()
    // CLAIM: a table procedure that sets xRec.Code is called in the extension OnBeforeValidate trigger; stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FCdEb, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## EB out XK// | A// ## T FCdEb XK// | A// ## T out XK// | A// ## EA XK// | A// ## A XK// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgCd_Eb_Stored_Full()
    // CLAIM: a table procedure that sets xRec.Code is called in the extension OnBeforeValidate trigger; stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FCdEb, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## EB out XK/A/orig | A/A/orig ## T FCdEb XK/A/orig | A/A/orig ## T out XK/A/orig | A/A/orig ## EA XK/A/orig | A/A/orig ## A XK/A/orig | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgCd_Eb_Temp_Blank()
    // CLAIM: a table procedure that sets xRec.Code is called in the extension OnBeforeValidate trigger; temporary variable of the stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FCdEb, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## EB out XK// | A// ## T FCdEb XK// | A// ## T out XK// | A// ## EA XK// | A// ## A XK// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgCd_Eb_Temp_Full()
    // CLAIM: a table procedure that sets xRec.Code is called in the extension OnBeforeValidate trigger; temporary variable of the stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FCdEb, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## EB out XK/A/orig | A/A/orig ## T FCdEb XK/A/orig | A/A/orig ## T out XK/A/orig | A/A/orig ## EA XK/A/orig | A/A/orig ## A XK/A/orig | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgRc_Bs_Stored_Blank()
    // CLAIM: a table procedure that does xRec := Rec (Rec and xRec hold the same values in this cell, so it does not show whether the assignment ran; see XRecAssignRecView.al) is called in the OnBefore subscriber; stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FRcBs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## B out A// | A// ## EB A// | A// ## T FRcBs A// | A// ## T out A// | A// ## EA A// | A// ## A A// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgRc_Bs_Stored_Full()
    // CLAIM: a table procedure that does xRec := Rec (Rec and xRec hold the same values in this cell, so it does not show whether the assignment ran; see XRecAssignRecView.al) is called in the OnBefore subscriber; stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FRcBs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## B out A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## T FRcBs A/A/orig | A/A/orig ## T out A/A/orig | A/A/orig ## EA A/A/orig | A/A/orig ## A A/A/orig | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgRc_Bs_Temp_Blank()
    // CLAIM: a table procedure that does xRec := Rec (Rec and xRec hold the same values in this cell, so it does not show whether the assignment ran; see XRecAssignRecView.al) is called in the OnBefore subscriber; temporary variable of the stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FRcBs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## B out A// | A// ## EB A// | A// ## T FRcBs A// | A// ## T out A// | A// ## EA A// | A// ## A A// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgRc_Bs_Temp_Full()
    // CLAIM: a table procedure that does xRec := Rec (Rec and xRec hold the same values in this cell, so it does not show whether the assignment ran; see XRecAssignRecView.al) is called in the OnBefore subscriber; temporary variable of the stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FRcBs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## B out A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## T FRcBs A/A/orig | A/A/orig ## T out A/A/orig | A/A/orig ## EA A/A/orig | A/A/orig ## A A/A/orig | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgRc_As_Stored_Blank()
    // CLAIM: a table procedure that does xRec := Rec (Rec and xRec hold the same values in this cell, so it does not show whether the assignment ran; see XRecAssignRecView.al) is called in the OnAfter subscriber; stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FRcAs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## T FRcAs A// | A// ## T out A// | A// ## EA A// | A// ## A A// | A// ## A out A// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgRc_As_Stored_Full()
    // CLAIM: a table procedure that does xRec := Rec (Rec and xRec hold the same values in this cell, so it does not show whether the assignment ran; see XRecAssignRecView.al) is called in the OnAfter subscriber; stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FRcAs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## T FRcAs A/A/orig | A/A/orig ## T out A/A/orig | A/A/orig ## EA A/A/orig | A/A/orig ## A A/A/orig | A/A/orig ## A out A/A/orig | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgRc_As_Temp_Blank()
    // CLAIM: a table procedure that does xRec := Rec (Rec and xRec hold the same values in this cell, so it does not show whether the assignment ran; see XRecAssignRecView.al) is called in the OnAfter subscriber; temporary variable of the stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FRcAs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## T FRcAs A// | A// ## T out A// | A// ## EA A// | A// ## A A// | A// ## A out A// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgRc_As_Temp_Full()
    // CLAIM: a table procedure that does xRec := Rec (Rec and xRec hold the same values in this cell, so it does not show whether the assignment ran; see XRecAssignRecView.al) is called in the OnAfter subscriber; temporary variable of the stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FRcAs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## T FRcAs A/A/orig | A/A/orig ## T out A/A/orig | A/A/orig ## EA A/A/orig | A/A/orig ## A A/A/orig | A/A/orig ## A out A/A/orig | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgRc_Tr_Stored_Blank()
    // CLAIM: a table procedure that does xRec := Rec (Rec and xRec hold the same values in this cell, so it does not show whether the assignment ran; see XRecAssignRecView.al) is called in the table OnValidate trigger; stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FRcTr, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## T FRcTr A// | A// ## T out A// | A// ## EA A// | A// ## A A// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgRc_Tr_Stored_Full()
    // CLAIM: a table procedure that does xRec := Rec (Rec and xRec hold the same values in this cell, so it does not show whether the assignment ran; see XRecAssignRecView.al) is called in the table OnValidate trigger; stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FRcTr, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## T FRcTr A/A/orig | A/A/orig ## T out A/A/orig | A/A/orig ## EA A/A/orig | A/A/orig ## A A/A/orig | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgRc_Tr_Temp_Blank()
    // CLAIM: a table procedure that does xRec := Rec (Rec and xRec hold the same values in this cell, so it does not show whether the assignment ran; see XRecAssignRecView.al) is called in the table OnValidate trigger; temporary variable of the stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FRcTr, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## T FRcTr A// | A// ## T out A// | A// ## EA A// | A// ## A A// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgRc_Tr_Temp_Full()
    // CLAIM: a table procedure that does xRec := Rec (Rec and xRec hold the same values in this cell, so it does not show whether the assignment ran; see XRecAssignRecView.al) is called in the table OnValidate trigger; temporary variable of the stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FRcTr, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## T FRcTr A/A/orig | A/A/orig ## T out A/A/orig | A/A/orig ## EA A/A/orig | A/A/orig ## A A/A/orig | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgRc_Eb_Stored_Blank()
    // CLAIM: a table procedure that does xRec := Rec (Rec and xRec hold the same values in this cell, so it does not show whether the assignment ran; see XRecAssignRecView.al) is called in the extension OnBeforeValidate trigger; stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FRcEb, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## EB out A// | A// ## T FRcEb A// | A// ## T out A// | A// ## EA A// | A// ## A A// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgRc_Eb_Stored_Full()
    // CLAIM: a table procedure that does xRec := Rec (Rec and xRec hold the same values in this cell, so it does not show whether the assignment ran; see XRecAssignRecView.al) is called in the extension OnBeforeValidate trigger; stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FRcEb, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## EB out A/A/orig | A/A/orig ## T FRcEb A/A/orig | A/A/orig ## T out A/A/orig | A/A/orig ## EA A/A/orig | A/A/orig ## A A/A/orig | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgRc_Eb_Temp_Blank()
    // CLAIM: a table procedure that does xRec := Rec (Rec and xRec hold the same values in this cell, so it does not show whether the assignment ran; see XRecAssignRecView.al) is called in the extension OnBeforeValidate trigger; temporary variable of the stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FRcEb, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## EB out A// | A// ## T FRcEb A// | A// ## T out A// | A// ## EA A// | A// ## A A// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgRc_Eb_Temp_Full()
    // CLAIM: a table procedure that does xRec := Rec (Rec and xRec hold the same values in this cell, so it does not show whether the assignment ran; see XRecAssignRecView.al) is called in the extension OnBeforeValidate trigger; temporary variable of the stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FRcEb, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## EB out A/A/orig | A/A/orig ## T FRcEb A/A/orig | A/A/orig ## T out A/A/orig | A/A/orig ## EA A/A/orig | A/A/orig ## A A/A/orig | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgIn_Bs_Stored_Blank()
    // CLAIM: a table procedure that does xRec.Init() is called in the OnBefore subscriber; stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FInBs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## B out A// | A// ## EB A// | A// ## T FInBs A// | A// ## T out A// | A// ## EA A// | A// ## A A// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgIn_Bs_Stored_Full()
    // CLAIM: a table procedure that does xRec.Init() is called in the OnBefore subscriber; stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FInBs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## B out A// | A/A/orig ## EB A// | A/A/orig ## T FInBs A// | A/A/orig ## T out A// | A/A/orig ## EA A// | A/A/orig ## A A// | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgIn_Bs_Temp_Blank()
    // CLAIM: a table procedure that does xRec.Init() is called in the OnBefore subscriber; temporary variable of the stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FInBs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## B out A// | A// ## EB A// | A// ## T FInBs A// | A// ## T out A// | A// ## EA A// | A// ## A A// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgIn_Bs_Temp_Full()
    // CLAIM: a table procedure that does xRec.Init() is called in the OnBefore subscriber; temporary variable of the stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FInBs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## B out A// | A/A/orig ## EB A// | A/A/orig ## T FInBs A// | A/A/orig ## T out A// | A/A/orig ## EA A// | A/A/orig ## A A// | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgIn_As_Stored_Blank()
    // CLAIM: a table procedure that does xRec.Init() is called in the OnAfter subscriber; stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FInAs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## T FInAs A// | A// ## T out A// | A// ## EA A// | A// ## A A// | A// ## A out A// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgIn_As_Stored_Full()
    // CLAIM: a table procedure that does xRec.Init() is called in the OnAfter subscriber; stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FInAs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## T FInAs A/A/orig | A/A/orig ## T out A/A/orig | A/A/orig ## EA A/A/orig | A/A/orig ## A A/A/orig | A/A/orig ## A out A// | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgIn_As_Temp_Blank()
    // CLAIM: a table procedure that does xRec.Init() is called in the OnAfter subscriber; temporary variable of the stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FInAs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## T FInAs A// | A// ## T out A// | A// ## EA A// | A// ## A A// | A// ## A out A// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgIn_As_Temp_Full()
    // CLAIM: a table procedure that does xRec.Init() is called in the OnAfter subscriber; temporary variable of the stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FInAs, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## T FInAs A/A/orig | A/A/orig ## T out A/A/orig | A/A/orig ## EA A/A/orig | A/A/orig ## A A/A/orig | A/A/orig ## A out A// | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgIn_Tr_Stored_Blank()
    // CLAIM: a table procedure that does xRec.Init() is called in the table OnValidate trigger; stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FInTr, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## T FInTr A// | A// ## T out A// | A// ## EA A// | A// ## A A// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgIn_Tr_Stored_Full()
    // CLAIM: a table procedure that does xRec.Init() is called in the table OnValidate trigger; stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FInTr, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## T FInTr A/A/orig | A/A/orig ## T out A// | A/A/orig ## EA A// | A/A/orig ## A A// | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgIn_Tr_Temp_Blank()
    // CLAIM: a table procedure that does xRec.Init() is called in the table OnValidate trigger; temporary variable of the stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FInTr, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## T FInTr A// | A// ## T out A// | A// ## EA A// | A// ## A A// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgIn_Tr_Temp_Full()
    // CLAIM: a table procedure that does xRec.Init() is called in the table OnValidate trigger; temporary variable of the stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FInTr, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## T FInTr A/A/orig | A/A/orig ## T out A// | A/A/orig ## EA A// | A/A/orig ## A A// | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgIn_Eb_Stored_Blank()
    // CLAIM: a table procedure that does xRec.Init() is called in the extension OnBeforeValidate trigger; stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FInEb, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## EB out A// | A// ## T FInEb A// | A// ## T out A// | A// ## EA A// | A// ## A A// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgIn_Eb_Stored_Full()
    // CLAIM: a table procedure that does xRec.Init() is called in the extension OnBeforeValidate trigger; stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row";
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FInEb, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## EB out A// | A/A/orig ## T FInEb A// | A/A/orig ## T out A// | A/A/orig ## EA A// | A/A/orig ## A A// | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;

    [Test]
    procedure AsgIn_Eb_Temp_Blank()
    // CLAIM: a table procedure that does xRec.Init() is called in the extension OnBeforeValidate trigger; temporary variable of the stored table; xRec blank before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Init();
        R."Code" := 'A';
        Log.Take();
        R.Validate(FInEb, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A// | A// ## EB A// | A// ## EB out A// | A// ## T FInEb A// | A// ## T out A// | A// ## EA A// | A// ## A A// | A//');
        Observer.Expect('after', 'A//');
        Observer.Verify();
    end;

    [Test]
    procedure AsgIn_Eb_Temp_Full()
    // CLAIM: a table procedure that does xRec.Init() is called in the extension OnBeforeValidate trigger; temporary variable of the stored table; xRec full before the Validate: what every later reader and the caller read from xRec and Rec
    var
        R: Record "XB Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.Take();
        R.Validate(FInEb, 'N');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B A/A/orig | A/A/orig ## EB A/A/orig | A/A/orig ## EB out A// | A/A/orig ## T FInEb A// | A/A/orig ## T out A// | A/A/orig ## EA A// | A/A/orig ## A A// | A/A/orig');
        Observer.Expect('after', 'A/A/orig');
        Observer.Verify();
    end;
}
