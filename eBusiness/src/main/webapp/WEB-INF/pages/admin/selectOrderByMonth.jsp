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
    <title>按月统计</title>
    <link rel="stylesheet" href="static/css/app.css">
    <script src="static/js/echarts.min.js"></script>
</head>
<body>
<jsp:include page="nav.jsp"/>
<div class="container">
    <div class="panel panel-primary">
        <div class="panel-heading">
            <h3 class="panel-title">近1年的订单统计</h3>
        </div>
        <div class="panel-body">
            <div id="demo" style="width: 100%; height: 420px;"></div>
        </div>
    </div>
</div>
<script>
    var chart = echarts.init(document.getElementById('demo'));
    var option = {
        tooltip: {
            trigger: 'axis',
            axisPointer: {
                type: 'shadow'
            }
        },
        grid: {
            left: '3%',
            right: '4%',
            bottom: '3%',
            containLabel: true
        },
        xAxis: {
            type: 'category',
            data: ${months},
            axisTick: {
                alignWithLabel: true
            }
        },
        yAxis: {
            type: 'value'
        },
        series: [
            {
                data: ${totalAmount},
                type: 'bar',
                name: '销量（万元）'
            }
        ]
    };
    chart.setOption(option);
</script>
</body>
</html>
