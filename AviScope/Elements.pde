//THE ELEMENTS TAB!!
//Alex
abstract class Element{
    public int x=0;
    public int y=0;
    public int height=0;
    public int width=0;
    public boolean visible=true;
    public int borderWidth=0;
    public String innerText="";
    public String id="";
    public String className="";
    public SupElement sup;

    public void move(int x,int y){
        if(this.sup==null){
            this.x=x;
            this.y=y;
        }else{
            this.x=x+sup.x;
            this.y=y+sup.y;
        }
    }
    public int getFullWidth(){
        return this.width+2*borderWidth;
    }
    public int getFullHeight(){
        return height+2*borderWidth;
    }
    // public void updateWidth(int width){
    //     this.width=width;
    // }
    // public void updateVisible(boolean visible){
    //     if(this.visible!=visible){
    //         this.visible=visible;
    //     }
    //     // System.out.println(this.visible+","+this.innerText);
    // }
    public abstract void draw();
    public abstract boolean mousePressed();
    public abstract boolean mouseWheel();
    public abstract boolean mouseReleased();
    public abstract void keyPressed();
    public abstract void keyReleased();
}

import java.util.ArrayList;

class SupElement extends Element{
    private ArrayList<Element>elements=new ArrayList<Element>();

    public ArrayList<Element>getElements(){
        return elements;
    }
    

    // @Override
    // public void move(int x,int y){
    //     this.heightUpdate();
    //     this.widthUpdate();
    //     super.move(x, y);
    // }

    //  create sub element
    public void append(Element element){
        element.sup=this;
        // element.move(this.x,this.y);
        elements.add(element);

        // if(element.getFullHeight()>this.height){
        //     this.heightUpdate();
        // }
        // if(element.getFullWidth()>this.width){
        //     this.widthUpdate();
        // }
    }
 
    public void subKeyPressed(Element sub){};
    //  remove all
    public void remove(){
        for(int i=elements.size()-1;0<=i;i--){
            this.elements.remove(i);
        }
    }

    public void subPressed(Element sub){}

    //  draw all sub element
    @Override
    public void draw(){
        for(int i=0,length=elements.size();i<length;i++){
            final Element TARGET=elements.get(i);
            if(TARGET.visible){
                TARGET.draw();
            }
        }
    }

    //  fire event at all sub element until one responded
    //  looped is reversed to prioritize last draw element
    @Override
    public boolean mousePressed(){
        for(int i=elements.size()-1;0<=i;i--){
            final Element TARGET=elements.get(i);
            if(TARGET.visible){
                // System.out.println(TARGET.id);
                if(TARGET.mousePressed()){
                    return true;
                }
            }
        }
        return false;
    }

    @Override
    public boolean mouseWheel(){
        for(int i=elements.size()-1;0<=i;i--){
            final Element TARGET=elements.get(i);
            if(TARGET.visible){
                if(TARGET.mouseWheel()){
                    return true;
                };
            }
        }
        return false;
    }

    @Override
    public boolean mouseReleased(){
        for(int i=elements.size()-1;0<=i;i--){
            final Element TARGET=elements.get(i);
            if(TARGET.visible){
                if(TARGET.mouseReleased()){
                    return true;
                }
            }
        }
        return false;
    }

    @Override
    public void keyPressed(){
        for(int i=0,length=elements.size();i<length;i++){
            final Element TARGET=elements.get(i);
            if(TARGET.visible){
                TARGET.keyPressed();
            }
        }
    }

    @Override
    public void keyReleased(){
        for(int i=0,length=elements.size();i<length;i++){
            final Element TARGET=elements.get(i);
            if(TARGET.visible){
                TARGET.keyReleased();
            }
        }
    }
}

class TextElement extends Element{

    private int fontSize;
    TextElement(String innerText){
        this.innerText=innerText;
    }

    public void setSize(int width,int height,int fontSize){
        this.width=width;
        this.height=height;
        this.fontSize=fontSize;
    }

    // public void setInnerText(){
        
    //     // this.height=fontSize;
    // }


//Mohammed Hussain
    @Override
    public void draw(){
        textSize(this.fontSize);
        text(
            this.innerText,
            this.x+this.borderWidth,
            this.y+this.borderWidth,
            this.width,
            this.height
        );
    }

    @Override
    public boolean mousePressed(){return false;}

    @Override
    public boolean mouseWheel(){return false;}

    @Override
    public boolean mouseReleased(){return false;}

    @Override
    public void keyPressed(){}

    @Override
    public void keyReleased(){}
}

class TextRect extends Element{
    public int fontSize=-1;
    public color backgroundColor=#0F1A2A;
    // TextRect(){
    //     // this.width=256;
    //     // this.height=FONT_SIZE;
    // }

    TextRect(String innerText){
        this.innerText=innerText;
    }

    TextRect(String innerText,int fontSize){
        this.innerText=innerText;
        this.fontSize=fontSize;
    }

    public void setSize(int width,int height){
        this.width=width;
        this.height=height;
        if(this.fontSize==-1){
            this.fontSize=this.height;
        }
    }

    @Override
    public void draw(){
        // System.out.println(this.innerText);
        textSize(this.fontSize);
        // System.out.println(1);
        noStroke();
        fill(#000000);
        rect(
            this.x,
            this.y,
            this.width+this.borderWidth*2,
            this.height+this.borderWidth*2
        );
        fill(backgroundColor);
        rect(
            this.x+this.borderWidth,
            this.y+this.borderWidth,
            this.width,
            this.height
        );
        fill(#000000);
        text(
            this.innerText,
            this.x+this.borderWidth,
            this.y+this.borderWidth,
            this.width,
            this.height
        );
    }

    @Override
    public boolean mousePressed(){
        // System.out.println(this.visible);
        if(
            mouseX>=this.x&&
            mouseX<=this.x+this.getFullWidth()&&
            mouseY>=this.y&&
            mouseY<=this.y+this.getFullHeight()&&
            this.visible
        ){
            sup.subPressed(this);
            return true;
        }
        return false;
    }

    @Override
    public boolean mouseWheel(){return false;}

    @Override
    public boolean mouseReleased(){return false;}

    @Override
    public void keyPressed(){}

    @Override
    public void keyReleased(){}
}

// import java.util.ArrayList;

//Lalith + Tadha 
class VerticalContainer extends SupElement{
    // private int headH=0;

    @Override
    public void append(Element element) {
        super.append(element);
        element.move(0,this.height);
        // System.out.println(this.height);
        if(element.visible){
            this.height+=element.getFullHeight();
            if(element.width>this.width){
                this.width=element.width;
            }
            // if(sup!=null)
            //     sup.heightUpdate();
        }
        // if(element.getFullWidth()<this.width){
        //     this.updateWidth(element.getFullWidth());
        // }
    }

    @Override
    public void remove(){
        super.remove();
        this.height=0;
    }

    // @Override
    // public void move(int x, int y){
    //     // super.move(x, y);
    // }

    @Override
    public void subPressed(Element sub){
        sup.subPressed(sub);
    }

    // @Override
    // void heightUpdate(){
    //     this.height=0;
    //     ArrayList<Element>elements=super.getElements();
    //     for(int i=0,length=elements.size();i<length;i++){
    //         Element element=elements.get(i);
    //         if(element.visible){
    //             element.move(0,0+this.height);
    //             height+=element.getFullHeight();
    //         }
            
    //         // if(element==sub){
    //         //     for(int j=i,lengthj=elements.size();j<lengthj;j++){

    //         //     };
    //         //     break;
    //         // }
    //     }
    // }

    // @Override
    // void elementVisibleUpdated(Element sub){
    //     this.heightUpdate();
    // }


}

class CardElement extends SupElement{
    private int borderRadius=10;
    public color backgroundColor=#0F1A2A;
    private color borderColor;
}
