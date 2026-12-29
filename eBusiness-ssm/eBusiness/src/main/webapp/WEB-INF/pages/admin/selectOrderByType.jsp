<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String path = request.getContextPath();
    String basePath = request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort() + path + "/";
%>
<!DOCTYPE html>
<html>
<head>
    <base href="<%=basePath%>">
    <meta charset="UTF-8">
    <title>按类型统计</title>
    <link rel="stylesheet" href="static/css/app.css">
    <script src="static/js/echarts.min.js"></script>
</head>
<body>
<jsp:include page="nav.jsp"/>
<div class="container">
    <div class="panel panel-primary">
        <div class="panel-heading">
            <h3 class="panel-title">近一年的订单统计</h3>
        </div>
        <div class="panel-body">
            <div id="demo" style="width: 100%; height: 420px;"></div>
        </div>
    </div>
</div>
<script>
    var chart = echarts.init(document.getElementById('demo'));
    var typenames = ${typenames};
    var totalAmount = ${totalAmount};
    var dataList = [];
    for (var i = 0; i < typenames.length; i++) {
        dataList[i] = {value: totalAmount[i], name: typenames[i]};
    }
    var option = {
        title: {
            text: '按商品分类统计订单',
            subtext: '单位：万元',
            left: 'center'
        },
        tooltip: {
            trigger: 'item'
        },
        legend: {
            orient: 'vertical',
            left: 'left'
        },
        series: [
            {
                name: '订单量',
                type: 'pie',
                radius: '50%',
                data: dataList,
                emphasis: {
                    itemStyle: {
                        shadowBlur: 10,
                        shadowOffsetX: 0,
                        shadowColor: 'rgba(0, 0, 0, 0.5)'
                    }
                }
            }
        ]
    };
    chart.setOption(option);
</script>
</body>
</html>
