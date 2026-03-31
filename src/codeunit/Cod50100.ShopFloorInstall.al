codeunit 50100 "Shop Floor Install"
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    var
        ShopFloorSetup: Record "Shop Floor Setup";
        Functions: Codeunit "Shop Floor Functions";
    begin
        if ShopFloorSetup.Get() then
            exit;

        ShopFloorSetup.Init();
        ShopFloorSetup.Insert(true);

        if ShopFloorSetup."Shop Floor Employee Nos." = '' then begin
            Functions.CreateNoSeries('SF-EMP', 'SF-EMP-%1', '1', 1, '1');
            ShopFloorSetup."Shop Floor Employee Nos." := 'SF-EMP';
        end;

        if ShopFloorSetup."Quality Test Nos." = '' then begin
            Functions.CreateNoSeries('QUALITY', 'QUALITY-%1', '1', 1, '1');
            ShopFloorSetup."Quality Test Nos." := 'QUALITY';
        end;

        ShopFloorSetup.Modify();
    end;
}