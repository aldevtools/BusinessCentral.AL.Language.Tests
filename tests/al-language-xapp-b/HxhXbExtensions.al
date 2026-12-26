// Extension of tests/al-language-xapp-a/HxhXaObjects.al (al-runner issue 8230).
namespace AlLanguage.XappB;

using AlLanguage.XappA;

pageextension 52425 "XB HXH Quiet Ext" extends "XA HXH Part Quiet"
{
    trigger OnOpenPage()
    var
        Log: Codeunit "XA HXH Log";
    begin
        Log.Add('PartExtOpen');
    end;
}
