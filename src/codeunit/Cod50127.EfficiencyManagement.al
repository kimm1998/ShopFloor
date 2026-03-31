codeunit 50127 "Efficiency Management"
{
    procedure CalculateEfficiency(UserID: Code[50]; WorkDate: Date): Decimal
    var
        ShopTimeSheet: Record "Shop Time Sheet";
        TotalOutput: Decimal;
        TotalHours: Decimal;
    begin
        ShopTimeSheet.SetRange("User ID", UserID);
        ShopTimeSheet.SetRange("Posting Date", WorkDate);
        if ShopTimeSheet.FindSet() then begin
            repeat
                TotalOutput += ShopTimeSheet."Output Quantity"; 
                TotalHours += ShopTimeSheet."Run Time"; 
            until ShopTimeSheet.Next() = 0;
        end;

        if TotalHours = 0 then
            exit(0);
        exit((TotalOutput / TotalHours) * 100);
    end;
}