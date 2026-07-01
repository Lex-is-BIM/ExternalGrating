local dim = Style.GetParameterValues().Dimensions
local gen = Style.GetParameterValues().General
local tFrame = 80
local a = dim.Width
local b = dim.Height
local n = dim.NumberLamellas
local symboilicPlac = Placement3D(Point3D(0,0,0),Vector3D(0,1,0),Vector3D(1,0,0))


function housing()
    local contour = CreateRectangle2D(Point2D(0,0),0,a,b)
    function extrudeHousing(OutwardOffset,InwardOffset,t)
        local extParam =  ExtrusionParameters(t)
        extParam.OutwardOffset = OutwardOffset
        extParam.InwardOffset = InwardOffset
        return Extrude(contour,extParam)
    end   
    return Unite(extrudeHousing(40,0,5),extrudeHousing(0,5,70)):Shift(0,0,-70)
end

function lamellsF()
    local lamell = CreateBlock(a-10,6,90):Shift(0,0,-90):Rotate(CreateXAxis3D(),-math.pi/4):Shift(0,b/2-8,-2)
    local lamells = lamell
    for i=1, n-1 do
        local s = (b-79)/(n-1)
        lamells = Unite(lamells,lamell:Clone():Shift(0,-s*i,0))
    end
    return lamells
end
local solid = Unite(housing(),lamellsF())
local detalGeometry = ModelGeometry()

function symbolic()
    local y1 = 180
    local y2 = 180+100/math.tan(math.pi/6)
    if gen.PurposeSystem == "Exhaust" then
        y1 = 180+100/math.tan(math.pi/6)
        y2 = 180
    end
    local sympolicPl = CreatePolyline2D({
        Point2D(0,y1),Point2D(-100,y2),Point2D(100,y2),Point2D(0,y1)})
    local symbolicSet = GeometrySet2D():AddCurve(sympolicPl)
    return symbolicSet:AddMaterialColorSolidArea(FillArea(sympolicPl))
end

detalGeometry:AddSolid(solid)
detalGeometry:AddGeometrySet2D(symbolic(),symboilicPlac)

local symbolicSet = symbolic():AddCurve(CreateLineSegment2D(Point2D(-a/2,0),Point2D(a/2,0)):Shift(0,80))
local symbolic = ModelGeometry():AddGeometrySet2D(symbolicSet,symboilicPlac)

--Style.SetDetailedGeometry(detalGeometry)
Style.SetSymbolicGeometry(symbolic)
Style.GetPort("Port1"):SetDuctParameters(dim.ConnectorType,RectangularProfile(a, b))

