;;; netlist_to_schematic_v2.il -- same netlist format as v1, with two changes:
;;;  1. key=value is a PARAMETER only if key is w l fw nf (any other key is a terminal),
;;;     so lowercase terminal names (in_a, clk, d ...) work.
;;;  2. instances are packed left-to-right by their real symbol width, wrapping rows,
;;;     so large hierarchical symbols do not overlap.
;;; Usage: load("netlist_to_schematic_v2.il")  slBuild("braedonh1" "dff_r.net")

slParams = list("w" "l" "fw" "nf")
slStub   = 0.25
slGap    = 1.5
slRowMax = 40.0
slTGap   = 0.75
slPRow   = 2.0
slPinX   = -2.5

procedure(slParse(path)
  let((p line toks cellName pins devs kind nm lib cell rest args prm kv)
    p = infile(path)
    unless(p error("sl: cannot open %s\n" path))
    while(gets(line p)
      toks = parseString(line " \t\n")
      when(toks && !rexMatchp("^[*#]" car(toks))
        kind = car(toks)
        cond(
          (kind == "cell" cellName = cadr(toks))
          (kind == "pin"  pins = cons(list(cadr(toks) caddr(toks)) pins))
          (member(kind list("nmos" "pmos" "inst"))
            nm = cadr(toks)
            if(kind == "inst"
              then lib = caddr(toks)  cell = nth(3 toks)  rest = nthcdr(4 toks)
              else lib = "gpdk045"  cell = if(kind == "nmos" "nmos1v" "pmos1v")  rest = nthcdr(2 toks))
            args = nil  prm = nil
            foreach(tk rest
              kv = parseString(tk "=")
              if(member(car(kv) slParams)
                then prm = cons(kv prm)
                else args = cons(kv args)))
            devs = cons(list(kind nm lib cell reverse(args) reverse(prm)) devs))
          (t printf("sl: skipped line: %s" line)))))
    close(p)
    unless(cellName error("sl: netlist has no cell line\n"))
    list(cellName reverse(pins) reverse(devs))))

procedure(slStubIt(cv inst tn net)
  let((tm fig box c ic dx dy p2 wr)
    tm = if(tn car(setof(x inst~>master~>terminals x~>name == tn))
               car(inst~>master~>terminals))
    if(tm && tm~>pins
      then
        fig = car(tm~>pins)~>fig
        box = dbTransformBBox(fig~>bBox inst~>transform)
        c = centerBox(box)  ic = centerBox(inst~>bBox)
        dx = xCoord(c) - xCoord(ic)  dy = yCoord(c) - yCoord(ic)
        p2 = if(abs(dx) > abs(dy)
                list(xCoord(c) + if(dx > 0 slStub -slStub) yCoord(c))
                list(xCoord(c) yCoord(c) + if(dy > 0 slStub -slStub)))
        wr = car(schCreateWire(cv "draw" "full" list(c p2) 0.0625 0.0625 0.0))
        schCreateWireLabel(cv wr p2 net "lowerCenter" "R0" "fixed" 0.0625 nil)
      else printf("sl: %s has no terminal %L  <-- CHECK\n" inst~>name tn))))

procedure(slBuild(lib path)
  let((r cellName pins devs cv master inst bb wd ht x y rowH i pm pinInst pdir nBad xn xp ox oy)
    r = slParse(path)
    cellName = car(r)  pins = cadr(r)  devs = caddr(r)
    cv = dbOpenCellViewByType(lib cellName "schematic" "schematic" "w")
    unless(cv error("sl: cannot open %s/%s/schematic for write\n" lib cellName))
    x = 0.0  y = 0.0  rowH = 0.0  nBad = 0  xn = 0.0  xp = 0.0
    foreach(dv devs
      master = dbOpenCellViewByType(nth(2 dv) nth(3 dv) "symbol" nil "r")
      unless(master error("sl: no symbol view for %s/%s\n" nth(2 dv) nth(3 dv)))
      bb = master~>bBox
      wd = xCoord(cadr(bb)) - xCoord(car(bb))
      ht = yCoord(cadr(bb)) - yCoord(car(bb))
      cond(
        (car(dv) == "nmos" ox = xn  oy = 0.0  xn = xn + wd + slTGap)
        (car(dv) == "pmos" ox = xp  oy = slPRow  xp = xp + wd + slTGap)
        (t
          when(x > 0.0 && x + wd > slRowMax  x = 0.0  y = y - rowH - slGap  rowH = 0.0)
          ox = x  oy = y  x = x + wd + slGap  rowH = max(rowH ht)))
      inst = schCreateInst(cv master cadr(dv) list(ox - xCoord(car(bb)) oy - yCoord(cadr(bb))) "R0")
      unless(inst error("sl: could not place %s\n" cadr(dv)))
      foreach(kv nth(5 dv) dbReplaceProp(inst car(kv) "string" cadr(kv)))
      foreach(kv nth(4 dv) slStubIt(cv inst car(kv) cadr(kv)))
      when(length(nth(4 dv)) != length(master~>terminals)
        printf("sl: %s connects %d of %d terminals  <-- CHECK\n" cadr(dv) length(nth(4 dv)) length(master~>terminals))
        nBad = nBad + 1))
    i = 0
    foreach(pn pins
      cond(
        (cadr(pn) == "in"  pm = "ipin"  pdir = "input")
        (cadr(pn) == "out" pm = "opin"  pdir = "output")
        (t                 pm = "iopin" pdir = "inputOutput"))
      master = dbOpenCellViewByType("basic" pm "symbol" nil "r")
      pinInst = schCreatePin(cv master car(pn) pdir nil list(slPinX -0.75 * i) "R0")
      when(pinInst slStubIt(cv pinInst nil car(pn)))
      i = i + 1)
    schCheck(cv)
    dbSave(cv)
    printf("sl: done -> %s/%s/schematic  (%d instances, %d pins, %d warnings)\n"
           lib cellName length(devs) length(pins) nBad)
    t))

procedure(slBuildAll(lib dir cells)
  foreach(c cells slBuild(lib strcat(dir "/" c ".net"))))

printf("sl v2: loaded.  slBuildAll(\"braedonh1\" \"<dir>\" list(\"dff_r\" ...))\n")
