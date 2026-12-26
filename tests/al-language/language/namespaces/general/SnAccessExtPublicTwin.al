// Scope: in-scope
// Probe: written for aldevtools/BusinessCentral.AL.Runner#9893.
// Twins: "SNA Ext Row". The Closed twin (XApp A, Access = Internal) declares OnPing itself. The Public twin (XApp C) declares no
// event: this table extension of the Public twin declares an event of the same name.
namespace LT.SNA.Tests;

using LT.SNA.Public;

tableextension 60000 "SNA Ext Row Public Ext" extends "SNA Ext Row"
{
    procedure PingExt()
    begin
        OnPing();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPing()
    begin
    end;
}
