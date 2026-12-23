// @expect AL0122 | Cannot implicitly convert type 'Enum Microsoft.Inventory.Item."Item Type"' to 'Enum MncEmf.Twin5051."Item Type"'.
// al-runner issue 9912: in a namespace with its own enum named like the enum of Item.Type, the field is still of its own
// enum type, so it does not convert to a variable of the file's enum in a report request page.
// Runtime counterpart: tests/al-language/types/enum-option/EnumMemberFieldTypeItemTwin.al.
// The enum here has the field's enum's name on purpose (the MNC prefix would make it another name).
namespace MncEmf.Twin5051;

using Microsoft.Inventory.Item;

enum 55051 "Item Type"
{
    value(5; Service) { }
    value(7; OnlyTwin) { }
}

report 55051 "MNC EMF Report 5051"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = Item;

        trigger OnOpenPage()
        var
            Twin: Enum "Item Type";
        begin
            Twin := Rec.Type;
        end;
    }
}
