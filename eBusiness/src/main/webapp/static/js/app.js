function deleteGoods(id) {
    if (!window.confirm("你确定真的要删除吗？")) {
        return;
    }
    fetch("goods/delete", {
        method: "DELETE",
        headers: {"Content-Type": "application/json"},
        body: JSON.stringify({id: id})
    }).then(function (response) {
        return response.json();
    }).then(function (data) {
        alert(data.msg);
        if (data.msg.indexOf("成功") >= 0) {
            window.location.reload();
        }
    }).catch(function () {
        alert("请求失败");
    });
}

function deleteType(id) {
    if (!window.confirm("你确定真的要删除吗？")) {
        return;
    }
    fetch("type/delete", {
        method: "DELETE",
        headers: {"Content-Type": "application/json"},
        body: JSON.stringify({id: id})
    }).then(function (response) {
        return response.json();
    }).then(function (data) {
        alert(data.msg);
        if (data.msg.indexOf("成功") >= 0) {
            window.location.reload();
        }
    }).catch(function () {
        alert("请求失败");
    });
}

function focusGoods(id) {
    fetch("index/focus", {
        method: "POST",
        headers: {"Content-Type": "application/json"},
        body: JSON.stringify({id: id})
    }).then(function (response) {
        return response.text();
    }).then(function (data) {
        if (data === "noLogin") {
            alert("请先登录！");
            window.location.href = "user/toLogin";
        } else if (data === "ok") {
            alert("收藏成功！");
        } else if (data === "no") {
            alert("该商品已收藏！");
        } else {
            alert("收藏失败！");
        }
    }).catch(function () {
        alert("请求失败");
    });
}

function checkRegister() {
    var pwd = document.getElementById("regPwd").value;
    var confirmPwd = document.getElementById("regConfirm").value;
    if (pwd.length < 6) {
        alert("密码长度不能少于6位！");
        return false;
    }
    if (pwd !== confirmPwd) {
        alert("两次输入的密码不一致！");
        return false;
    }
    return true;
}

function checkPwd() {
    var pwd = document.getElementById("pwd").value;
    var confirmPwd = document.getElementById("confirmPwd").value;
    if (pwd.length < 6) {
        alert("密码长度不能少于6位！");
        return false;
    }
    if (pwd !== confirmPwd) {
        alert("两次输入的密码不一致！");
        return false;
    }
    return true;
}
