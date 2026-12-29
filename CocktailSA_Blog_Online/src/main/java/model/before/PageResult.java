package model.before;

import java.util.List;

public class PageResult<T> {
    private List<T> items;
    private int currentPage;
    private int pageSize;
    private int totalCount;
    private int totalPage;

    public PageResult(List<T> items, int currentPage, int pageSize, int totalCount) {
        this.items = items;
        this.currentPage = currentPage;
        this.pageSize = pageSize;
        this.totalCount = totalCount;
        int pages = (int) Math.ceil(totalCount * 1.0 / pageSize);
        this.totalPage = Math.max(pages, 1);
    }

    public List<T> getItems() {
        return items;
    }

    public int getCurrentPage() {
        return currentPage;
    }

    public int getPageSize() {
        return pageSize;
    }

    public int getTotalCount() {
        return totalCount;
    }

    public int getTotalPage() {
        return totalPage;
    }

    public boolean isHasPrevious() {
        return currentPage > 1;
    }

    public boolean isHasNext() {
        return currentPage < totalPage;
    }

    public int getPreviousPage() {
        return Math.max(1, currentPage - 1);
    }

    public int getNextPage() {
        return Math.min(totalPage, currentPage + 1);
    }

    public int getStartIndex() {
        return (currentPage - 1) * pageSize;
    }
}
