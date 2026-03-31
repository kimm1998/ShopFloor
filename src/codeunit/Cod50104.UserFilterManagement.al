codeunit 50104 "ShopFloor User Filter Mngement"
{

    procedure ApplyDispatchListFilter(var Rec: Record "Dispatch List Line"; EmployeeNo: Code[20])
    var
        Filter: Text[2048];
    begin
        Filter := GetRoutingFilter(EmployeeNo);

        if Filter <> '' then begin
            Rec.SetView(Filter);
        end;
        Rec.SetRange(Hide, false);
    end;

    procedure ApplyTimeListFilter(Rec: Record "Shop Floor Employee Group"; EmployeeNo: Code[20])
    var
        Filter: Text[2048];
    begin
        Filter := GetRoutingFilter(EmployeeNo);

        if Filter <> '' then begin
            Rec.SetView(Filter);
        end;
    end;

    procedure GetSupervisorRoutingFilter(EmployeeNo: Code[20]): Text
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
        ShopFloorEmployeeGroup: Record "Shop Floor Employee Group";
    begin
        if not ShopFloorEmployee.Get(EmployeeNo) then
            exit('');

        if (ShopFloorEmployee."Employee Group Code" <> '') and
           ShopFloorEmployeeGroup.Get(ShopFloorEmployee."Employee Group Code")
        then
            exit(ShopFloorEmployeeGroup."Dispatch Filter");

        exit('');
    end;

    procedure GetRoutingFilter(EmployeeNo: Code[20]): Text
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
        ShopFloorEmployeeGroup: Record "Shop Floor Employee Group";
    begin
        if not ShopFloorEmployee.Get(EmployeeNo) then
            exit('');

        if (ShopFloorEmployee."Employee Group Code" <> '') and
           ShopFloorEmployeeGroup.Get(ShopFloorEmployee."Employee Group Code")
        then
            exit(ShopFloorEmployeeGroup."Dispatch Filter");

        exit('');
    end;
}