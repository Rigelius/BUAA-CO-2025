l = 180
h = 130
res = ""

for i in range(8):  # 第i列
    for j in range(4):
        res += f"""
    <comp lib="0" loc="({90+i*l},{120+j*h})" name="Tunnel">
      <a name="facing" val="north"/>
      <a name="label" val="WE"/>
    </comp>
    <comp lib="0" loc="({110+i*l},{90+j*h})" name="Tunnel">
      <a name="facing" val="north"/>
      <a name="label" val="clk"/>
    </comp>
    <comp lib="4" loc="({130+i*l},{70+j*h})" name="Register">
      <a name="width" val="32"/>
      <a name="label" val="{8*j+i}"/>
    </comp>
    <comp lib="1" loc="({80+i*l},{90+j*h})" name="AND Gate">
      <a name="facing" val="north"/>
      <a name="size" val="30"/>
      <a name="inputs" val="2"/>
    </comp>
    <comp lib="0" loc="({70+i*l},{60+j*h})" name="Tunnel">
      <a name="facing" val="east"/>
      <a name="width" val="32"/>
      <a name="label" val="{8*j+i}"/>
    </comp>
    <comp lib="0" loc="({120+i*l},{90+j*h})" name="Tunnel">
      <a name="facing" val="north"/>
      <a name="label" val="reset"/>
    </comp>
    <comp lib="0" loc="({70+i*l},{120+j*h})" name="Tunnel">
      <a name="facing" val="north"/>
      <a name="label" val="f{8*j+i}"/>
    </comp>
    <comp lib="0" loc="({70+i*l},{80+j*h})" name="Tunnel">
      <a name="facing" val="east"/>
      <a name="width" val="32"/>
      <a name="label" val="WD"/>
    </comp>
    <comp lib="2" loc="({100+i*l},{70+j*h})" name="Multiplexer">
      <a name="width" val="32"/>
      <a name="enable" val="false"/>
    </comp>
    <comp lib="0" loc="({130+i*l},{70+j*h})" name="Tunnel">
      <a name="width" val="32"/>
      <a name="label" val="{8*j+i}"/>
    </comp>
"""




with open('out.txt', 'w', encoding='utf-8') as f:
    f.write(res)

print("已成功将输出写入 out.txt 文件")