// @expect AL0122 | Cannot implicitly convert type 'Enum Microsoft.Inventory.Item."Item Type"' to 'Enum MncEmf.Twin5052."Item Type"'.
// al-runner issue 9912: in a namespace with its own enum named like the enum of Item.Type, the field is still of its own
// enum type, so it does not convert to a variable of the file's enum in a xmlport request page.
// Runtime counterpart: tests/al-language/types/enum-option/EnumMemberFieldTypeItemTwin.al.
// The enum here has the field's enum's name on purpose (the MNC prefix would make it another name).
namespace MncEmf.Twin5052;

using Microsoft.Inventory.Item;

enum 55052 "Item Type"
{
    value(5; Service) { }
    value(7; OnlyTwin) { }
}

xmlport 55052 "MNC EMF XmlPort 5052"
{
    Direction = Export;

    schema
    {
        textelement(Root) { }
    }

    requestpage
    {
        trigger OnInit()
        var
            Item: Record Item;
            Twin: Enum "Item Type";
        begin
            Twin := Item.Type;
        end;
    }
}
